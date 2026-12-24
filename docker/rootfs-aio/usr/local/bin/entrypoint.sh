#!/bin/bash
set -eo pipefail

# Set timezone
if [ -n "$TZ" ]; then
    ln -snf /usr/share/zoneinfo/$TZ /etc/localtime
    echo $TZ > /etc/timezone
fi

# Setup directories for EXTERNAL services only (PostgreSQL, Valkey)
# NOTE: App directories (config, data, sqlite, logs) are created by the server binary
# External services need special ownership that binary can't set
mkdir -p /data/db/postgres /data/db/valkey /run/postgresql /run/valkey
chown -R postgres:postgres /data/db/postgres /run/postgresql
chmod 700 /data/db/postgres
chmod 755 /run/valkey

# The PostgreSQL tools are not on PATH: the image links their versioned directory to this stable path
PG_BIN=/usr/local/lib/postgresql-bin

# Initialize PostgreSQL if not already done
if [ ! -f /data/db/postgres/PG_VERSION ]; then
    echo "Initializing PostgreSQL database..."
    su - postgres -c "$PG_BIN/initdb --auth-local=trust -D /data/db/postgres"

    # Copy optimized config from /config/postgres/
    cp /config/postgres/postgresql.conf /data/db/postgres/postgresql.conf

    # Start PostgreSQL temporarily to create database and user
    su - postgres -c "$PG_BIN/pg_ctl -D /data/db/postgres -l /data/log/postgres/init.log start"
    sleep 3

    # Persist the generated credential beside the database so restarts reuse it.
    DB_PASSWORD="${DB_PASSWORD:-$(openssl rand -hex 24)}"
    (umask 077; printf '%s' "$DB_PASSWORD" > /data/db/postgres/app-password)
    # Create application database and user while temporary local trust auth is active.
    su - postgres -c "$PG_BIN/psql -c \"CREATE USER ${DB_USER:-casgarage} WITH PASSWORD '${DB_PASSWORD}';\""
    su - postgres -c "$PG_BIN/psql -c \"CREATE DATABASE ${DB_NAME:-casgarage} OWNER ${DB_USER:-casgarage};\""
    su - postgres -c "$PG_BIN/psql -c \"GRANT ALL PRIVILEGES ON DATABASE ${DB_NAME:-casgarage} TO ${DB_USER:-casgarage};\""

    # Require password authentication for local clients after bootstrap.
    sed -i 's/^local[[:space:]]\+all[[:space:]]\+all[[:space:]]\+.*/local   all   all   scram-sha-256/' /data/db/postgres/pg_hba.conf

    # Stop PostgreSQL (supervisor will start it)
    su - postgres -c "$PG_BIN/pg_ctl -D /data/db/postgres stop"
fi

# The persistent credential is authoritative after initial database setup.
if [ ! -f /data/db/postgres/app-password ]; then
    echo "PostgreSQL credential file is missing; refusing to start with an unknown password." >&2
    exit 1
fi
DB_PASSWORD="$(cat /data/db/postgres/app-password)"
# The separate DB_* settings, not a URL: a URL needs a host, and the socket is a DB_HOST unix:// value ("Separate settings (DB_*)")
export DB_TYPE="postgres" DB_HOST="unix:///run/postgresql" DB_NAME DB_USER DB_PASSWORD

# Set Tor enabled flag for supervisor
export TOR_ENABLED="${TOR_ENABLED:-false}"

# I2P_ENABLED is not exported here: the binary's own default is ON in an application container. I2P_ENABLED=false on the
# first run seeds i2p.enabled: false (init-only); later, set that key. The app prefers the i2pd binary and falls back to SAM.

# Start supervisor (manages postgresql + valkey + app; the app manages Tor itself)
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf
