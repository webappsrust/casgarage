//! Built-in task scheduler
//!
//! Runs the recurring tasks as tokio tasks:
//! - Certificate renewal check
//! - Database cleanup
//! - Health checks
//! - Session cleanup

use anyhow::Result;
use jiff::{RoundMode, ToSpan, Unit, Zoned, ZonedRound, civil::Weekday};
use tokio::{sync::Mutex, task::JoinHandle};
use tracing::info;

/// When a task runs, in the server's local time
#[derive(Debug, Clone, Copy)]
enum Schedule {
    /// Every day at the given hour
    Daily(i8),
    /// Every week on the given day and hour
    Weekly(Weekday, i8),
    /// Every given number of minutes, aligned to the hour
    Minutes(i8),
    /// At the start of every hour
    Hourly,
}

impl Schedule {
    /// First run strictly after `now`
    fn next_after(self, now: &Zoned) -> Result<Zoned> {
        let next = match self {
            Schedule::Daily(hour) => {
                let today = now
                    .date()
                    .at(hour, 0, 0, 0)
                    .to_zoned(now.time_zone().clone())?;
                if today > *now {
                    today
                } else {
                    today.checked_add(1.day())?
                }
            }
            Schedule::Weekly(day, hour) => {
                let mut run = Schedule::Daily(hour).next_after(now)?;
                while run.weekday() != day {
                    run = run.checked_add(1.day())?;
                }
                run
            }
            Schedule::Minutes(step) => {
                let minute = now.round(truncate_to(Unit::Minute))?;
                let wait = step - minute.minute() % step;
                minute.checked_add(i64::from(wait).minutes())?
            }
            Schedule::Hourly => now.round(truncate_to(Unit::Hour))?.checked_add(1.hour())?,
        };
        Ok(next)
    }
}

/// Rounding that drops everything below the unit
fn truncate_to(unit: Unit) -> ZonedRound {
    ZonedRound::new().smallest(unit).mode(RoundMode::Trunc)
}

/// A named task and its schedule
#[derive(Debug, Clone, Copy)]
struct Task {
    name: &'static str,
    schedule: Schedule,
}

impl Task {
    /// Wait for each run time and report the run
    async fn run(self) {
        loop {
            let now = Zoned::now();
            let wait = match self.schedule.next_after(&now) {
                Ok(next) => now.duration_until(&next).unsigned_abs(),
                Err(error) => {
                    tracing::error!("Cannot schedule {}: {}", self.name, error);
                    return;
                }
            };
            tokio::time::sleep(wait).await;
            info!("Running {}", self.name);
        }
    }
}

/// Scheduler for background tasks
#[derive(Default)]
pub struct Scheduler {
    tasks: Mutex<Vec<Task>>,
    handles: Mutex<Vec<JoinHandle<()>>>,
}

impl Scheduler {
    /// Create and configure scheduler
    pub async fn new() -> Result<Self> {
        info!("⏰ Initializing task scheduler...");

        Ok(Scheduler::default())
    }

    /// Start the scheduler
    pub async fn start(&self) -> Result<()> {
        info!("▶️  Starting scheduler...");
        let tasks = self.tasks.lock().await;
        let mut handles = self.handles.lock().await;
        handles.extend(tasks.iter().map(|task| tokio::spawn(task.run())));
        info!("✓ Scheduler started");
        Ok(())
    }

    /// Stop the scheduler
    pub async fn stop(&self) -> Result<()> {
        info!("⏸️  Stopping scheduler...");
        for handle in self.handles.lock().await.drain(..) {
            handle.abort();
        }
        info!("✓ Scheduler stopped");
        Ok(())
    }

    /// Register a task
    async fn add(&self, name: &'static str, schedule: Schedule) -> Result<()> {
        self.tasks.lock().await.push(Task { name, schedule });
        info!("✓ Scheduled {}", name);
        Ok(())
    }

    /// Add certificate renewal task (daily at 3 AM)
    pub async fn schedule_cert_renewal(&self) -> Result<()> {
        self.add("certificate renewal check", Schedule::Daily(3))
            .await
    }

    /// Add database cleanup task (Sunday at 2 AM)
    pub async fn schedule_database_cleanup(&self) -> Result<()> {
        self.add("database cleanup", Schedule::Weekly(Weekday::Sunday, 2))
            .await
    }

    /// Add health check task (every 5 minutes)
    pub async fn schedule_health_checks(&self) -> Result<()> {
        self.add("health check", Schedule::Minutes(5)).await
    }

    /// Add session cleanup task (hourly)
    pub async fn schedule_session_cleanup(&self) -> Result<()> {
        self.add("session cleanup", Schedule::Hourly).await
    }

    /// Initialize all default scheduled tasks
    pub async fn init_default_tasks(&self) -> Result<()> {
        self.schedule_cert_renewal().await?;
        self.schedule_database_cleanup().await?;
        self.schedule_health_checks().await?;
        self.schedule_session_cleanup().await?;

        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn test_scheduler_creation() {
        let scheduler = Scheduler::new().await.unwrap();
        scheduler.init_default_tasks().await.unwrap();
        scheduler.start().await.unwrap();
        assert_eq!(scheduler.handles.lock().await.len(), 4);
        scheduler.stop().await.unwrap();
        assert!(scheduler.handles.lock().await.is_empty());
    }

    #[test]
    fn test_next_run_times() {
        // A Thursday
        let now: Zoned = "2026-12-24T03:07:30+00:00[UTC]".parse().unwrap();
        let next = |schedule: Schedule| schedule.next_after(&now).unwrap().to_string();

        assert_eq!(next(Schedule::Daily(3)), "2026-12-25T03:00:00+00:00[UTC]");
        assert_eq!(
            next(Schedule::Weekly(Weekday::Sunday, 2)),
            "2026-12-27T02:00:00+00:00[UTC]"
        );
        assert_eq!(next(Schedule::Minutes(5)), "2026-12-24T03:10:00+00:00[UTC]");
        assert_eq!(next(Schedule::Hourly), "2026-12-24T04:00:00+00:00[UTC]");
    }
}
