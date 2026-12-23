## Project description

CasGarage is a self-hosted, S3-compatible object storage server with a complete administrative web interface, shipped as one self-contained program. It gives self-hosters, small and medium business IT teams, enterprise infrastructure teams and developers their own object storage, from a single Raspberry Pi to a multi-site cluster, without depending on a cloud vendor.

It replaces MinIO, AWS S3, Wasabi and Backblaze B2, and secondarily Ceph RGW, SeaweedFS and OpenStack Swift. It has its own storage engine: geo-distributed storage that keeps data safe and readable when a disk, a node or a site fails, and that is as comfortable on three small machines over home connections as in a data center. CasGarage is MIT licensed from end to end, unlike Garage and MinIO, which are AGPL. What sets it apart is that everything an operator does with the storage can be done in the web interface and through the API, with defaults that are ready for production.

## Project variables

project_name:    casgarage
project_org:     webappsrust
# STABLE — set at first-time setup; change only on an explicit rename or fork reset
internal_name:   casgarage
internal_org:    webappsrust
app_name:        CasGarage
maintainer_name: Jason Hempstead (casjay)
maintainer_email: casjay@yahoo.com

## Business logic

### Product scope & non-goals

**Target users:**
- Self-hosters replacing cloud storage with their own hardware
- SMB IT teams
- Enterprise infrastructure teams running on-premises or compliant storage
- Developers needing an S3-compatible test environment
- Operators of distributed storage across several locations

**Buckets:**
- Create, list, search, configure, rename (moving its objects) and delete with confirmation
- Public or private access, bucket policies (S3 policy JSON) with templates and a policy simulator
- Versioning (enable, suspend), lifecycle rules, object locking (retention, legal hold, WORM)
- CORS rules, static website hosting, quotas (size and object count), default encryption
- Replication rules, access logging to another bucket, event notifications to webhooks

**Objects:**
- Upload (single, multiple, folders, drag and drop, resumable multipart), download (single, or folders as ZIP), delete (single, bulk), copy, move and rename
- Folder-style browsing with breadcrumbs
- Metadata including custom metadata, tags, per-object ACLs, version history, range reads
- Pre-signed download and upload links with an expiry
- Server-side encryption with server-held or customer-provided keys

**Access keys:**
- Create, list with last-used date, rotate with an overlap period, revoke
- Read-only, read-write or admin permission; per-key bucket restrictions, IP allow list and rate limit
- Temporary credentials

**Storage engine (our own):**
- Single node with one disk up to many nodes across three or more sites, grown without recreating the deployment or moving data by hand
- Protection by replication (1 to 5 copies; 3 by default in a cluster) or erasure coding (chosen data and parity shares), selectable per bucket
- Copies and shares are spread across disks, nodes and sites so that losing any one failure domain loses no data
- Every object is checksummed on write, verified on read and by scheduled background scrubs; damaged or missing copies are repaired automatically
- Deduplication and optional compression
- Efficient for both very many small objects and very large objects (up to 5 TiB)
- Several data directories per node with capacity limits; capacity-weighted placement; SSD and HDD tiers
- Add, drain and retire nodes and disks while serving requests; rebalancing is automatic, resumable, rate limited and shows progress
- A preview of where data will move, and whether it fits, before a layout change is applied
- One namespace across sites, per-bucket replication, automatic failover, per-site priority and bandwidth limits, replication lag tracking, manual resynchronization, maintenance mode for a node or site
- Space from deleted data is reclaimed in the background
- Rolling upgrades without downtime; stored data stays readable across upgrades

**Migration:** copy buckets, with metadata, tags and versions, from any S3-compatible service (AWS, MinIO, Garage, SeaweedFS, RustFS and others), resumable and verified.

**Operations:**
- Dashboard: storage used and free per site, bucket and object counts, request rate, bandwidth, latency percentiles, active clients, cluster health, recent errors, largest and busiest buckets, history graphs
- Alerts: disk space, replication lag, node offline, error rate, bandwidth, quota, certificate expiry and custom metric rules
- Alert delivery: email, webhook, Slack, Discord, Microsoft Teams, PagerDuty and a custom script
- Backup and recovery: scheduled, incremental and encrypted backups of cluster state and bucket data to external S3 or a filesystem, retention, integrity checks, point-in-time restore, restore testing, recovery objective tracking
- Audit trail of administrative actions and per-bucket access logs, exportable as CSV or JSON
- Command-line management of buckets, keys, nodes and backups

**Sign-in:**
- Local accounts with optional two-factor authentication
- LDAP / Active Directory, OAuth2 / OpenID Connect and SAML 2.0

**Constraints:**
- One self-contained program that works on first run with no external services
- Every action in the web interface is also available in the API
- Deterministic behavior only
- Written from scratch and MIT licensed: published designs and documentation may inform it; no code is taken from AGPL or other copyleft projects
- Runs on small hardware such as a Raspberry Pi and on large servers

**Non-goals:**
- No AI or machine learning features
- Not a general file sync or collaboration suite
- Not a route-for-route clone of the AWS S3 API: only the operations listed below
- No on-disk compatibility with MinIO, Garage or any other storage engine; data moves in through S3
- No other storage protocols: no Swift, SFTP, FTP, WebDAV, NFS or filesystem mount
- No table or vector buckets (Iceberg, S3 Tables, S3 Vectors)
- No external key management service
- No paid tiers or feature gating

**Later releases (not required for the first):** archive storage tier, full-text metadata search, S3 Select, tiering to a remote S3 service, multi-tenancy with usage tracking, federation between clusters, edge caching for geo-routing, mobile monitoring app.

**S3 client compatibility:** existing S3 clients and SDKs (AWS CLI, boto3 and the like) work unchanged, along with backup and sync tools such as rclone and restic:
- Path-style and virtual-hosted-style addressing
- AWS Signature Version 4: header, pre-signed link, browser form upload, and chunked uploads with or without trailers
- Upload and download checksums as current SDKs send them by default: CRC32, CRC32C, CRC64NVME, SHA-1, SHA-256 and Content-MD5
- Range requests, conditional reads, and conditional writes and deletes (create only if absent, replace only if unchanged)

| Operation | Request | Status |
|-----------|---------|--------|
| ListBuckets | GET / (signed) | Implemented |
| GetBucketLocation | GET /{bucket}?location | Implemented |
| ListObjects (version 1) | GET /{bucket} | Implemented |
| Browser form upload | POST /{bucket} | Implemented |
| UploadPartCopy | PUT /{bucket}/{key}?partNumber&uploadId with x-amz-copy-source | Implemented |
| GetObjectAttributes | GET /{bucket}/{key}?attributes | Implemented |
| Bucket tagging | GET, PUT, DELETE /{bucket}?tagging | Implemented |
| Public access block | GET, PUT, DELETE /{bucket}?publicAccessBlock | Implemented |
| Ownership controls | GET, PUT, DELETE /{bucket}?ownershipControls | Implemented |
| GetBucketPolicyStatus | GET /{bucket}?policyStatus | Implemented |
| CreateBucket, DeleteBucket, HeadBucket | PUT, DELETE, HEAD /{bucket} | Implemented |
| ListObjectsV2 | GET /{bucket}?list-type=2 | Implemented |
| PutObject, GetObject, HeadObject, DeleteObject | PUT, GET, HEAD, DELETE /{bucket}/{key} | Implemented |
| CopyObject | PUT /{bucket}/{key} with x-amz-copy-source | Implemented |
| DeleteObjects | POST /{bucket}?delete | Implemented |
| CreateMultipartUpload | POST /{bucket}/{key}?uploads | Implemented |
| UploadPart | PUT /{bucket}/{key}?partNumber&uploadId | Implemented |
| CompleteMultipartUpload, AbortMultipartUpload | POST, DELETE /{bucket}/{key}?uploadId | Implemented |
| ListParts, ListMultipartUploads | GET /{bucket}/{key}?uploadId, GET /{bucket}?uploads | Implemented |
| Versioning, ListObjectVersions | GET, PUT /{bucket}?versioning; GET /{bucket}?versions | Implemented |
| Bucket policy | GET, PUT, DELETE /{bucket}?policy | Implemented |
| Bucket CORS | GET, PUT, DELETE /{bucket}?cors | Implemented |
| Bucket website | GET, PUT, DELETE /{bucket}?website | Implemented |
| Bucket lifecycle | GET, PUT, DELETE /{bucket}?lifecycle | Implemented |
| Bucket encryption | GET, PUT, DELETE /{bucket}?encryption | Implemented |
| Bucket replication | GET, PUT, DELETE /{bucket}?replication | Implemented |
| Bucket notifications, logging | GET, PUT /{bucket}?notification, ?logging | Implemented |
| Object lock, retention, legal hold | GET, PUT ?object-lock, ?retention, ?legal-hold | Implemented |
| Object tagging | GET, PUT, DELETE /{bucket}/{key}?tagging | Implemented |
| Bucket and object ACLs | GET, PUT ?acl | Implemented |
| SelectObjectContent | POST /{bucket}/{key}?select | Not supported: later release |
| RestoreObject | POST /{bucket}/{key}?restore | Not supported: no archive tier yet |
| GetObjectTorrent | GET /{bucket}/{key}?torrent | Not supported: obsolete |
| Accelerate, request payment | GET, PUT /{bucket}?accelerate, ?requestPayment | Not supported: AWS billing and network features |
| Analytics, inventory, metrics, tiering configurations | GET, PUT, DELETE /{bucket}?analytics, ?inventory, ?metrics, ?intelligent-tiering | Not supported: the product has its own reporting |
| IAM and STS actions | POST / with Action | Not supported: keys and temporary credentials are managed through the native API |
| Signature Version 2 | any | Not supported: deprecated |

Collisions: bucket names equal to the program's own top-level paths (such as `api` and `server`) are reserved and cannot be created.

### Roles & permissions

- Administrator: full control of the server, cluster, users, keys and buckets
- Operator: runs buckets, nodes, backups and alerts; cannot manage administrators or security settings
- Viewer: read-only access to dashboards, settings and logs
- User: owns buckets and access keys within the limits an administrator sets, and sees only their own usage
- Access key: acts for a program through the S3 API or the native API, limited to its permission, buckets, source addresses and rate
- Anonymous: may only read what a bucket or object was explicitly made public, or use a valid pre-signed link

### Data model & sensitivity

- Bucket: name, owner, creation date, access setting, versioning, lock, quota, encryption, website, CORS, lifecycle, replication and notification settings. Owned by a user. Policies are sensitive.
- Multipart upload: bucket, key, parts, start time. Abandoned uploads expire.
- Temporary credential: identifier, secret, parent key, narrowed permission, expiry. Highly sensitive.
- Object: bucket, key, content, size, type, checksum, metadata, tags, ACL, versions, retention. Owned with its bucket. Content and custom metadata are sensitive.
- Access key: identifier, secret, owner, permission, allowed buckets and addresses, rate limit, expiry, last used. The secret is highly sensitive.
- Node: identity, address, capacity, data directories, state (active, draining, retired, maintenance), site. Site: name, location, priority, bandwidth limit.
- Replication state: what is stored where and what is still behind.
- Alert rule and delivery target: condition, threshold, destination. Destination credentials are sensitive.
- Backup: scope, time, destination, integrity state. Backup content and destination credentials are sensitive.
- Audit and access records: who did what, to what, from where, when. Sensitive.

**Business rules:**
- Bucket names follow the S3 naming rules and are unique across the cluster
- A write reported successful is already durable on enough disks, nodes and sites to survive the failure the bucket is configured for
- By default a successful write, overwrite or delete is seen by every later read and listing on every node; a bucket may be set to favor availability between sites instead, and the interface says what that gives up
- When too few nodes are reachable to keep these promises, the request fails; data is never silently accepted with less protection
- Writes that conflict in an availability-favoring bucket resolve to the latest write; with versioning on, every version is kept
- A conditional write succeeds for at most one of several competing clients
- A node that stops responding keeps its data assignments until an administrator retires it or the configured repair delay passes and its data is rebuilt elsewhere
- A locked object version cannot be deleted or overwritten before its retention ends or while under legal hold
- A bucket is private unless someone with the right to do so makes it public
- A quota is checked before a write is accepted
- A node is drained or retired only when its data can be fully protected elsewhere, unless an administrator confirms the loss of protection

### Trust boundaries & external services

- Untrusted: every S3 and API request, object names, contents, metadata and content types, policy and lifecycle documents, pre-signed link parameters
- A single node needs no external service. A cluster depends on the shared database and cache its nodes use; if they are unreachable, changes are refused and nothing acknowledged is lost
- Disks are not trusted to keep data intact: everything read is verified
- Cluster nodes and sites talk over authenticated, encrypted channels; a node is trusted only after an administrator admits it
- Identity providers (LDAP, OpenID Connect, SAML): trusted for identity only. If one is unreachable, its sign-ins fail and local administrator sign-in still works
- Notification and webhook targets, backup destinations: untrusted endpoints. Failure is retried and recorded, and never blocks storage operations
- Migration sources: untrusted; everything copied is validated and verified, and their credentials are kept encrypted and removed when the migration ends
- Certificate authority: if unreachable, the existing certificate stays in use and an alert is raised

### Threat model & abuse cases

- Assets: stored objects, access key secrets, administrator sessions, cluster membership, backups, audit records
- Attackers: anonymous internet clients, holders of a leaked key or link, a user reaching for another user's data, a rogue node, a compromised notification or backup target

| Threat | Required defense |
|--------|------------------|
| Credential stuffing and key guessing | Rate limits, lockout, two-factor |
| Access to another user's buckets or objects | Ownership and policy check on every request |
| Accidentally public data | Private by default, public state visible in the interface |
| Leaked key or pre-signed link | Expiry, restrictions, revocation, access records |
| Object names that escape the storage area | Names are never used as raw filesystem paths |
| Hostile content served from website hosting | Kept from acting with the administration interface's session |
| Server-side requests to internal addresses through webhooks or backup targets | Destinations validated; only administrators set internal ones |
| Storage or bandwidth exhaustion | Quotas, size limits, rate limits, disk alerts |
| Rogue node joining or replication interception | Admission by an administrator, authenticated encrypted channels |
| Silent disk corruption, lost or half-finished writes, power loss | Checksums, atomic durable writes, scrubbing, repair |
| Network partition between nodes or sites | No false success; defined conflict resolution |
| Malformed or oversized requests against the storage engine | Strict limits and validation before anything is stored |
| Tampering with retained data or audit records | Object locking, records not editable through the product |
| Misuse of the custom script channel or custom sign-in plugins | Configured by administrators only, never from request data |

### Security decisions & exceptions

- Access key secrets must be recoverable by the server to verify S3 request signatures, so they are kept encrypted and shown to the owner only when created
- Anonymous reads are allowed for buckets and objects explicitly made public, and for website hosting
- Customer-provided encryption keys are never stored
- Custom script delivery runs operator code by design and is limited to administrators

### API routes

S3-compatible operations are listed under "Product scope & non-goals". Native routes, all JSON:

| Method and path | Auth | Purpose and summary |
|-----------------|------|---------------------|
| GET, POST /api/{api_version}/buckets | User | List own buckets; create one from a name and settings |
| GET, PATCH, DELETE /api/{api_version}/buckets/{bucket} | Owner | Read, change or delete a bucket |
| GET /api/{api_version}/buckets/{bucket}/objects | Owner | List by prefix; keys, sizes, dates |
| GET, PUT, DELETE /api/{api_version}/buckets/{bucket}/objects/{key} | Owner | Download, upload or delete an object |
| POST /api/{api_version}/buckets/{bucket}/links | Owner | Make a pre-signed link from key, method and expiry |
| GET, POST /api/{api_version}/keys | User | List own keys; create one and return its secret once |
| GET, PATCH, DELETE /api/{api_version}/keys/{key_id} | Owner | Read, change or revoke a key |
| POST /api/{api_version}/keys/{key_id}/rotate | Owner | New secret with an overlap period |
| POST /api/{api_version}/keys/{key_id}/temporary | Owner | Short-lived credential from narrowed permission and lifetime |
| GET /api/{api_version}/server/{admin_path}/storage/nodes | Admin, operator | List nodes, capacity and state |
| GET, PATCH /api/{api_version}/server/{admin_path}/storage/nodes/{node_id} | Admin, operator | Read a node; set site, capacity, drain, retire or maintenance |
| GET, PATCH /api/{api_version}/server/{admin_path}/storage/layout | Admin, operator | Current layout; preview or apply a change |
| POST /api/{api_version}/server/{admin_path}/storage/scrub | Admin, operator | Start a scrub; returns progress |
| GET, POST /api/{api_version}/server/{admin_path}/storage/migrations | Admin | List or start a copy from an S3 service: endpoint, credentials, buckets |
| GET, DELETE /api/{api_version}/server/{admin_path}/storage/migrations/{migration_id} | Admin | Progress and errors; cancel |
| GET, POST /api/{api_version}/server/{admin_path}/storage/sites | Admin, operator | List or add sites |
| GET, PATCH, DELETE /api/{api_version}/server/{admin_path}/storage/sites/{site_id} | Admin, operator | Read, change or remove a site |
| POST /api/{api_version}/server/{admin_path}/storage/rebalance | Admin, operator | Start rebalancing; returns progress |
| GET, POST /api/{api_version}/server/{admin_path}/alerts | Admin, operator | List or create alert rules |
| PATCH, DELETE /api/{api_version}/server/{admin_path}/alerts/{alert_id} | Admin, operator | Change or delete a rule |

### Page routes

| Method and path | Page or action | Auth | Purpose, fields, paired API |
|-----------------|----------------|------|-----------------------------|
| GET /users/buckets | Bucket list | User | List and search; GET buckets |
| POST /users/buckets | Create bucket | User | name, access, versioning; POST buckets |
| GET /users/buckets/{bucket} | Bucket detail and object browser | Owner | GET bucket, GET objects |
| POST /users/buckets/{bucket} | Save bucket settings | Owner | settings fields; PATCH bucket |
| POST /users/buckets/{bucket}/delete | Delete bucket | Owner | confirm name; DELETE bucket |
| POST /users/buckets/{bucket}/upload | Upload | Owner | prefix, files; PUT object |
| GET /users/keys | Access key list | User | GET keys |
| POST /users/keys | Create key | User | name, permission, buckets, addresses, rate, expiry; POST keys |
| POST /users/keys/{key_id}/revoke | Revoke key | Owner | confirm; DELETE key |
| GET /server/{admin_path}/storage/nodes | Nodes | Admin, operator | GET nodes |
| POST /server/{admin_path}/storage/nodes/{node_id} | Change node | Admin, operator | site, capacity, state; PATCH node |
| GET /server/{admin_path}/storage/layout | Layout and preview | Admin, operator | GET layout |
| POST /server/{admin_path}/storage/layout | Apply layout | Admin, operator | changes, confirm; PATCH layout |
| GET /server/{admin_path}/storage/migrations | Migrations | Admin | GET migrations |
| POST /server/{admin_path}/storage/migrations | Start migration | Admin | endpoint, access key, secret, buckets; POST migrations |
| GET /server/{admin_path}/storage/sites | Sites | Admin, operator | GET sites |
| POST /server/{admin_path}/storage/sites | Add site | Admin, operator | name, location, priority; POST sites |
| GET /server/{admin_path}/alerts | Alerts | Admin, operator | GET alerts |
| POST /server/{admin_path}/alerts | Create alert | Admin, operator | condition, threshold, destination; POST alerts |

### Homepage

- title: Object storage you host yourself
- description: S3-compatible buckets and keys, managed in your browser
- actions: `sign-in` "Sign in" to the sign-in page (primary)
- sections:
  - `features`, "What you can do": `buckets` "Buckets and objects", `keys` "Access keys", `cluster` "Multi-site replication"
  - `quick-start`, "Quick start": `aws-cli`, lang `bash`, command `aws s3 ls --endpoint-url <server address>`

### UI components

| Name | Block and elements | Variants and states |
|------|--------------------|---------------------|
| Object browser | object-browser, __crumbs, __row, __actions | empty, loading, selected, error |
| Upload zone | upload-zone, __target, __queue, __item | idle, drag-over, uploading, done, failed |
| Policy editor | policy-editor, __input, __errors | valid, invalid |

### JavaScript features

| File | Where | User action | Why HTML and CSS cannot do it |
|------|-------|-------------|-------------------------------|
| static/js/components/upload-zone.js | Object browser | Drag and drop, resumable multipart upload with progress | Needs drop events, file splitting and progress reporting |
