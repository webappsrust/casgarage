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

**Organizations:** teams that own buckets and access keys as users do, with owner, admin and member roles

**Custom domains:** a user or organization points its own domain at one of its buckets, to serve its public files or static website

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

**Migration:**
- Copy buckets, with metadata, tags and versions, from any S3-compatible service (AWS, MinIO, Garage, SeaweedFS, RustFS and others), resumable and verified
- One-way import of an existing MinIO or Garage data directory

**Sharing and sync:** share links with expiry and password, sharing buckets and folders with other accounts, and folder sync through the command-line client

**Data lake:**
- S3 Tables: table buckets, namespaces and Apache Iceberg tables with automatic maintenance
- An Apache Iceberg REST catalog
- S3 Vectors: vector buckets and indexes with similarity search over vectors the client supplies; no models are run

**Encryption keys:** server-held, customer-provided, or managed keys from the built-in key store, HashiCorp Vault or AWS KMS

**Query and tiering:** S3 Select, an archive tier with restore, and lifecycle tiering to a remote S3 service

**File access protocols**, each off until an administrator enables it, signing in with access keys and obeying the same permissions, quotas, locks and audit as S3:

| Protocol | Listens on | Use |
|---|---|---|
| OpenStack Swift API | web address | Swift clients; OpenStack Keystone sign-in |
| WebDAV | web address, under `/dav` | mounting from desktop operating systems |
| FTP and FTPS | ports 21 and 990, plus a passive range | legacy transfer clients |
| SFTP | port 2022 (`sftp.port`) | SSH file transfer only |
| NFS 4.1 | port 2049 | mounting from servers |

**Standards implemented:**
- HTTP: RFC 9110, 9111, 9112, 9113, 3986, 7617
- WebDAV: RFC 4918 (Class 1 and Class 2 locking), 5689
- FTP: RFC 959, 1123 (section 4), 2228, 2389, 2428, 2640, 3659, 4217, 5797, 7151, 8996
- SSH: RFC 4250, 4251, 4252, 4253, 4254, 4256, 4344, 4419, 4716, 5656, 6668, 8160, 8268, 8270, 8308, 8332, 8709, 8731, 8758, 9142, 9519
- SFTP: draft-ietf-secsh-filexfer-02 (version 3)
- NFS: RFC 8881, 5531, 4506, 9289, 2203, 4121, 5403, 7861

| Not implemented | Reason |
|---|---|
| RFC 2773 (FTP with KEA and SKIPJACK) | obsolete ciphers |
| RFC 4335 (SSH break), SSH shell, command execution and port forwarding | SFTP only |
| RFC 4432 (RSA key exchange), RFC 4462 (SSH GSS-API), RFC 4819 (SSH public key subsystem) | weak or unused by SFTP clients |
| NFS 3 and 4.0 (RFC 1813, 7530), NFS extensions RFC 8276 and 9754 | only 4.1 is served |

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
- No paid tiers or feature gating
- No deprecated protocols such as AWS Signature Version 2

**Later releases (not required for the first):** full-text metadata search, usage tracking, federation between clusters, edge caching for geo-routing, mobile monitoring app.

**Full API compatibility** with Amazon S3, S3 Tables, S3 Vectors and the Iceberg REST catalog; partial compatibility with IAM and STS (the actions listed) and with OpenStack Swift. Existing S3 clients and SDKs (AWS CLI, boto3 and the like) work unchanged, along with backup and sync tools such as rclone and restic:
- Path-style and virtual-hosted-style addressing
- AWS Signature Version 4: header, pre-signed link, browser form upload, and chunked uploads with or without trailers
- Upload and download checksums as current SDKs send them by default: CRC32, CRC32C, CRC64NVME, SHA-1, SHA-256 and Content-MD5
- Range requests, conditional reads, and conditional writes and deletes (create only if absent, replace only if unchanged)

#### Amazon S3

| Operation | Request | Status |
|---|---|---|
| AbortMultipartUpload | DELETE /{Bucket}/{Key}?uploadId | Implemented |
| CompleteMultipartUpload | POST /{Bucket}/{Key}?uploadId | Implemented |
| CopyObject | PUT /{Bucket}/{Key} with x-amz-copy-source | Implemented |
| CreateBucket | PUT /{Bucket} | Implemented |
| CreateBucketMetadataConfiguration | POST /{Bucket}?metadataConfiguration | Implemented |
| CreateBucketMetadataTableConfiguration | POST /{Bucket}?metadataTable | Implemented |
| CreateMultipartUpload | POST /{Bucket}/{Key}?uploads | Implemented |
| CreateSession | GET /{Bucket}?session | Not supported: AWS directory buckets |
| DeleteBucket | DELETE /{Bucket} | Implemented |
| DeleteBucketAnalyticsConfiguration | DELETE /{Bucket}?analytics | Implemented |
| DeleteBucketCors | DELETE /{Bucket}?cors | Implemented |
| DeleteBucketEncryption | DELETE /{Bucket}?encryption | Implemented |
| DeleteBucketIntelligentTieringConfiguration | DELETE /{Bucket}?intelligent-tiering | Implemented |
| DeleteBucketInventoryConfiguration | DELETE /{Bucket}?inventory | Implemented |
| DeleteBucketLifecycle | DELETE /{Bucket}?lifecycle | Implemented |
| DeleteBucketMetadataConfiguration | DELETE /{Bucket}?metadataConfiguration | Implemented |
| DeleteBucketMetadataTableConfiguration | DELETE /{Bucket}?metadataTable | Implemented |
| DeleteBucketMetricsConfiguration | DELETE /{Bucket}?metrics | Implemented |
| DeleteBucketOwnershipControls | DELETE /{Bucket}?ownershipControls | Implemented |
| DeleteBucketPolicy | DELETE /{Bucket}?policy | Implemented |
| DeleteBucketReplication | DELETE /{Bucket}?replication | Implemented |
| DeleteBucketTagging | DELETE /{Bucket}?tagging | Implemented |
| DeleteBucketWebsite | DELETE /{Bucket}?website | Implemented |
| DeleteObject | DELETE /{Bucket}/{Key} | Implemented |
| DeleteObjectAnnotation | DELETE /{Bucket}/{Key}?annotation | Implemented |
| DeleteObjectTagging | DELETE /{Bucket}/{Key}?tagging | Implemented |
| DeleteObjects | POST /{Bucket}?delete | Implemented |
| DeletePublicAccessBlock | DELETE /{Bucket}?publicAccessBlock | Implemented |
| GetBucketAbac | GET /{Bucket}?abac | Implemented |
| GetBucketAccelerateConfiguration | GET /{Bucket}?accelerate | Not supported: AWS edge network |
| GetBucketAcl | GET /{Bucket}?acl | Implemented |
| GetBucketAnalyticsConfiguration | GET /{Bucket}?analytics | Implemented |
| GetBucketCors | GET /{Bucket}?cors | Implemented |
| GetBucketDefaultStorageClass | GET /{Bucket}?default-storage-class | Implemented |
| GetBucketEncryption | GET /{Bucket}?encryption | Implemented |
| GetBucketIntelligentTieringConfiguration | GET /{Bucket}?intelligent-tiering | Implemented |
| GetBucketInventoryConfiguration | GET /{Bucket}?inventory | Implemented |
| GetBucketLifecycle | GET /{Bucket}?lifecycle | Implemented |
| GetBucketLifecycleConfiguration | GET /{Bucket}?lifecycle | Implemented |
| GetBucketLocation | GET /{Bucket}?location | Implemented |
| GetBucketLogging | GET /{Bucket}?logging | Implemented |
| GetBucketMetadataConfiguration | GET /{Bucket}?metadataConfiguration | Implemented |
| GetBucketMetadataTableConfiguration | GET /{Bucket}?metadataTable | Implemented |
| GetBucketMetricsConfiguration | GET /{Bucket}?metrics | Implemented |
| GetBucketNotification | GET /{Bucket}?notification | Implemented |
| GetBucketNotificationConfiguration | GET /{Bucket}?notification | Implemented |
| GetBucketOwnershipControls | GET /{Bucket}?ownershipControls | Implemented |
| GetBucketPolicy | GET /{Bucket}?policy | Implemented |
| GetBucketPolicyStatus | GET /{Bucket}?policyStatus | Implemented |
| GetBucketReplication | GET /{Bucket}?replication | Implemented |
| GetBucketRequestPayment | GET /{Bucket}?requestPayment | Not supported: no billing |
| GetBucketTagging | GET /{Bucket}?tagging | Implemented |
| GetBucketVersioning | GET /{Bucket}?versioning | Implemented |
| GetBucketWebsite | GET /{Bucket}?website | Implemented |
| GetObject | GET /{Bucket}/{Key} | Implemented |
| GetObjectAcl | GET /{Bucket}/{Key}?acl | Implemented |
| GetObjectAnnotation | GET /{Bucket}/{Key}?annotation | Implemented |
| GetObjectAttributes | GET /{Bucket}/{Key}?attributes | Implemented |
| GetObjectLegalHold | GET /{Bucket}/{Key}?legal-hold | Implemented |
| GetObjectLockConfiguration | GET /{Bucket}?object-lock | Implemented |
| GetObjectRetention | GET /{Bucket}/{Key}?retention | Implemented |
| GetObjectTagging | GET /{Bucket}/{Key}?tagging | Implemented |
| GetObjectTorrent | GET /{Bucket}/{Key}?torrent | Not supported: obsolete |
| GetPart | GET /{Bucket}/{Key}?part | Implemented |
| GetPublicAccessBlock | GET /{Bucket}?publicAccessBlock | Implemented |
| HeadBucket | HEAD /{Bucket} | Implemented |
| HeadObject | HEAD /{Bucket}/{Key} | Implemented |
| ListBucketAnalyticsConfigurations | GET /{Bucket}?analytics | Implemented |
| ListBucketIntelligentTieringConfigurations | GET /{Bucket}?intelligent-tiering | Implemented |
| ListBucketInventoryConfigurations | GET /{Bucket}?inventory | Implemented |
| ListBucketMetricsConfigurations | GET /{Bucket}?metrics | Implemented |
| ListBuckets | GET / | Implemented |
| ListDirectoryBuckets | GET / | Not supported: AWS directory buckets |
| ListMultipartUploads | GET /{Bucket}?uploads | Implemented |
| ListObjectAnnotations | GET /{Bucket}/{Key}?annotation | Implemented |
| ListObjectVersions | GET /{Bucket}?versions | Implemented |
| ListObjects | GET /{Bucket} | Implemented |
| ListObjectsV2 | GET /{Bucket}?list-type=2 | Implemented |
| ListParts | GET /{Bucket}/{Key}?uploadId | Implemented |
| PutBucketAbac | PUT /{Bucket}?abac | Implemented |
| PutBucketAccelerateConfiguration | PUT /{Bucket}?accelerate | Not supported: AWS edge network |
| PutBucketAcl | PUT /{Bucket}?acl | Implemented |
| PutBucketAnalyticsConfiguration | PUT /{Bucket}?analytics | Implemented |
| PutBucketCors | PUT /{Bucket}?cors | Implemented |
| PutBucketDefaultStorageClass | PUT /{Bucket}?default-storage-class | Implemented |
| PutBucketEncryption | PUT /{Bucket}?encryption | Implemented |
| PutBucketIntelligentTieringConfiguration | PUT /{Bucket}?intelligent-tiering | Implemented |
| PutBucketInventoryConfiguration | PUT /{Bucket}?inventory | Implemented |
| PutBucketLifecycle | PUT /{Bucket}?lifecycle | Implemented |
| PutBucketLifecycleConfiguration | PUT /{Bucket}?lifecycle | Implemented |
| PutBucketLogging | PUT /{Bucket}?logging | Implemented |
| PutBucketMetricsConfiguration | PUT /{Bucket}?metrics | Implemented |
| PutBucketNotification | PUT /{Bucket}?notification | Implemented |
| PutBucketNotificationConfiguration | PUT /{Bucket}?notification | Implemented |
| PutBucketOwnershipControls | PUT /{Bucket}?ownershipControls | Implemented |
| PutBucketPolicy | PUT /{Bucket}?policy | Implemented |
| PutBucketReplication | PUT /{Bucket}?replication | Implemented |
| PutBucketRequestPayment | PUT /{Bucket}?requestPayment | Not supported: no billing |
| PutBucketTagging | PUT /{Bucket}?tagging | Implemented |
| PutBucketVersioning | PUT /{Bucket}?versioning | Implemented |
| PutBucketWebsite | PUT /{Bucket}?website | Implemented |
| PutObject | PUT /{Bucket}/{Key} | Implemented |
| PutObjectAcl | PUT /{Bucket}/{Key}?acl | Implemented |
| PutObjectAnnotation | PUT /{Bucket}/{Key}?annotation | Implemented |
| PutObjectLegalHold | PUT /{Bucket}/{Key}?legal-hold | Implemented |
| PutObjectLockConfiguration | PUT /{Bucket}?object-lock | Implemented |
| PutObjectRetention | PUT /{Bucket}/{Key}?retention | Implemented |
| PutObjectTagging | PUT /{Bucket}/{Key}?tagging | Implemented |
| PutPublicAccessBlock | PUT /{Bucket}?publicAccessBlock | Implemented |
| RenameObject | PUT /{Bucket}/{Key}?renameObject | Implemented |
| RestoreObject | POST /{Bucket}/{Key}?restore | Implemented |
| SelectObjectContent | POST /{Bucket}/{Key}?select&select-type=2 | Implemented |
| UpdateBucketMetadataAnnotationTableConfiguration | PUT /{Bucket}?metadataAnnotationTable | Implemented |
| UpdateBucketMetadataInventoryTableConfiguration | PUT /{Bucket}?metadataInventoryTable | Implemented |
| UpdateBucketMetadataJournalTableConfiguration | PUT /{Bucket}?metadataJournalTable | Implemented |
| UpdateObjectEncryption | PUT /{Bucket}/{Key}?encryption | Implemented |
| UploadPart | PUT /{Bucket}/{Key}?partNumber&uploadId | Implemented |
| UploadPartCopy | PUT /{Bucket}/{Key}?partNumber&uploadId with x-amz-copy-source | Implemented |
| WriteGetObjectResponse | POST /WriteGetObjectResponse | Not supported: needs AWS Lambda |
| Signature Version 2 | any | Not supported: deprecated |

#### Amazon S3 Tables

| Operation | Request | Status |
|---|---|---|
| CompleteTableMigration | POST /complete-table-migration | Implemented |
| CreateNamespace | PUT /namespaces/{tableBucketARN} | Implemented |
| CreateTable | PUT /tables/{tableBucketARN}/{namespace} | Implemented |
| CreateTableBucket | PUT /buckets | Implemented |
| DeleteNamespace | DELETE /namespaces/{tableBucketARN}/{namespace} | Implemented |
| DeleteStorageLensConfiguration | DELETE /storagelens/{storageLensId} | Not supported: AWS account-wide analytics service |
| DeleteTable | DELETE /tables/{tableBucketARN}/{namespace}/{name} | Implemented |
| DeleteTableBucket | DELETE /buckets/{tableBucketARN} | Implemented |
| DeleteTableBucketEncryption | DELETE /buckets/{tableBucketARN}/encryption | Implemented |
| DeleteTableBucketMetricsConfiguration | DELETE /buckets/{tableBucketARN}/metrics | Implemented |
| DeleteTableBucketPolicy | DELETE /buckets/{tableBucketARN}/policy | Implemented |
| DeleteTableBucketReplication | DELETE /table-bucket-replication | Implemented |
| DeleteTablePolicy | DELETE /tables/{tableBucketARN}/{namespace}/{name}/policy | Implemented |
| DeleteTableReplication | DELETE /table-replication | Implemented |
| DisassociateTableReplication | PUT /table-replication/disassociate | Implemented |
| GetChannel | GET /tables/channel | Implemented |
| GetNamespace | GET /namespaces/{tableBucketARN}/{namespace} | Implemented |
| GetStorageLensConfiguration | GET /storagelens/{storageLensId} | Not supported: AWS account-wide analytics service |
| GetTable | GET /get-table | Implemented |
| GetTableBucket | GET /buckets/{tableBucketARN} | Implemented |
| GetTableBucketEncryption | GET /buckets/{tableBucketARN}/encryption | Implemented |
| GetTableBucketLogging | GET /buckets/{tableBucketARN}/logging | Implemented |
| GetTableBucketMaintenanceConfiguration | GET /buckets/{tableBucketARN}/maintenance | Implemented |
| GetTableBucketMetricsConfiguration | GET /buckets/{tableBucketARN}/metrics | Implemented |
| GetTableBucketPolicy | GET /buckets/{tableBucketARN}/policy | Implemented |
| GetTableBucketReplication | GET /table-bucket-replication | Implemented |
| GetTableBucketStorageClass | GET /buckets/{tableBucketARN}/storage-class | Implemented |
| GetTableEncryption | GET /tables/{tableBucketARN}/{namespace}/{name}/encryption | Implemented |
| GetTableMaintenanceConfiguration | GET /tables/{tableBucketARN}/{namespace}/{name}/maintenance | Implemented |
| GetTableMaintenanceJobStatus | GET /tables/{tableBucketARN}/{namespace}/{name}/maintenance-job-status | Implemented |
| GetTableMetadataLocation | GET /tables/{tableBucketARN}/{namespace}/{name}/metadata-location | Implemented |
| GetTableMigration | GET /get-table-migration | Implemented |
| GetTablePolicy | GET /tables/{tableBucketARN}/{namespace}/{name}/policy | Implemented |
| GetTableRecordExpirationConfiguration | GET /table-record-expiration | Implemented |
| GetTableRecordExpirationJobStatus | GET /table-record-expiration-job-status | Implemented |
| GetTableReplication | GET /table-replication | Implemented |
| GetTableReplicationStatus | GET /replication-status | Implemented |
| GetTableStorageClass | GET /tables/{tableBucketARN}/{namespace}/{name}/storage-class | Implemented |
| ListNamespaces | GET /namespaces/{tableBucketARN} | Implemented |
| ListStorageLensConfigurations | GET /storagelens | Not supported: AWS account-wide analytics service |
| ListTableBuckets | GET /buckets | Implemented |
| ListTableMigrations | GET /list-table-migrations | Implemented |
| ListTables | GET /tables/{tableBucketARN} | Implemented |
| ListTagsForResource | GET /tag/{resourceArn} | Implemented |
| PutRows | POST /tables/rows | Implemented |
| PutStorageLensConfiguration | PUT /storagelens/{storageLensId} | Not supported: AWS account-wide analytics service |
| PutTableBucketEncryption | PUT /buckets/{tableBucketARN}/encryption | Implemented |
| PutTableBucketLogging | PUT /buckets/{tableBucketARN}/logging | Implemented |
| PutTableBucketMaintenanceConfiguration | PUT /buckets/{tableBucketARN}/maintenance/{type} | Implemented |
| PutTableBucketMetricsConfiguration | PUT /buckets/{tableBucketARN}/metrics | Implemented |
| PutTableBucketPolicy | PUT /buckets/{tableBucketARN}/policy | Implemented |
| PutTableBucketReplication | PUT /table-bucket-replication | Implemented |
| PutTableBucketStorageClass | PUT /buckets/{tableBucketARN}/storage-class | Implemented |
| PutTableMaintenanceConfiguration | PUT /tables/{tableBucketARN}/{namespace}/{name}/maintenance/{type} | Implemented |
| PutTablePolicy | PUT /tables/{tableBucketARN}/{namespace}/{name}/policy | Implemented |
| PutTableRecordExpirationConfiguration | PUT /table-record-expiration | Implemented |
| PutTableReplication | PUT /table-replication | Implemented |
| RenameTable | PUT /tables/{tableBucketARN}/{namespace}/{name}/rename | Implemented |
| StartTableMigration | POST /start-table-migration | Implemented |
| SyncTableMigration | POST /sync-table-migration | Implemented |
| TagResource | POST /tag/{resourceArn} | Implemented |
| UntagResource | DELETE /tag/{resourceArn} | Implemented |
| UpdateTableMetadataLocation | PUT /tables/{tableBucketARN}/{namespace}/{name}/metadata-location | Implemented |
| UpdateTableMigration | POST /update-table-migration | Implemented |

#### Amazon S3 Vectors

| Operation | Request | Status |
|---|---|---|
| CreateIndex | POST /CreateIndex | Implemented |
| CreateVectorBucket | POST /CreateVectorBucket | Implemented |
| DeleteIndex | POST /DeleteIndex | Implemented |
| DeleteVectorBucket | POST /DeleteVectorBucket | Implemented |
| DeleteVectorBucketPolicy | POST /DeleteVectorBucketPolicy | Implemented |
| DeleteVectors | POST /DeleteVectors | Implemented |
| GetIndex | POST /GetIndex | Implemented |
| GetVectorBucket | POST /GetVectorBucket | Implemented |
| GetVectorBucketLogging | POST /GetVectorBucketLogging | Implemented |
| GetVectorBucketPolicy | POST /GetVectorBucketPolicy | Implemented |
| GetVectors | POST /GetVectors | Implemented |
| ListIndexes | POST /ListIndexes | Implemented |
| ListTagsForResource | GET /tags/{resourceArn} | Implemented |
| ListVectorBuckets | POST /ListVectorBuckets | Implemented |
| ListVectors | POST /ListVectors | Implemented |
| PutVectorBucketDefaultIndexMode | POST /PutVectorBucketDefaultIndexMode | Implemented |
| PutVectorBucketLogging | POST /PutVectorBucketLogging | Implemented |
| PutVectorBucketPolicy | POST /PutVectorBucketPolicy | Implemented |
| PutVectors | POST /PutVectors | Implemented |
| QueryVectors | POST /QueryVectors | Implemented |
| TagResource | POST /tags/{resourceArn} | Implemented |
| UntagResource | DELETE /tags/{resourceArn} | Implemented |
| UpdateIndexMode | POST /UpdateIndexMode | Implemented |
| UpdateMetadataConfiguration | POST /UpdateMetadataConfiguration | Implemented |

#### Iceberg REST catalog

| Operation | Request | Status |
|---|---|---|
| getConfig | GET /v1/config | Implemented |
| getToken | POST /v1/oauth/tokens | Implemented |
| listNamespaces | GET /v1/{prefix}/namespaces | Implemented |
| createNamespace | POST /v1/{prefix}/namespaces | Implemented |
| loadNamespaceMetadata | GET /v1/{prefix}/namespaces/{namespace} | Implemented |
| namespaceExists | HEAD /v1/{prefix}/namespaces/{namespace} | Implemented |
| dropNamespace | DELETE /v1/{prefix}/namespaces/{namespace} | Implemented |
| updateProperties | POST /v1/{prefix}/namespaces/{namespace}/properties | Implemented |
| listTables | GET /v1/{prefix}/namespaces/{namespace}/tables | Implemented |
| createTable | POST /v1/{prefix}/namespaces/{namespace}/tables | Implemented |
| listFunctions | GET /v1/{prefix}/namespaces/{namespace}/functions | Implemented |
| loadFunction | GET /v1/{prefix}/namespaces/{namespace}/functions/{function} | Implemented |
| planTableScan | POST /v1/{prefix}/namespaces/{namespace}/tables/{table}/plan | Implemented |
| fetchPlanningResult | GET /v1/{prefix}/namespaces/{namespace}/tables/{table}/plan/{plan-id} | Implemented |
| cancelPlanning | DELETE /v1/{prefix}/namespaces/{namespace}/tables/{table}/plan/{plan-id} | Implemented |
| fetchScanTasks | POST /v1/{prefix}/namespaces/{namespace}/tables/{table}/tasks | Implemented |
| registerTable | POST /v1/{prefix}/namespaces/{namespace}/register | Implemented |
| loadTable | GET /v1/{prefix}/namespaces/{namespace}/tables/{table} | Implemented |
| updateTable | POST /v1/{prefix}/namespaces/{namespace}/tables/{table} | Implemented |
| dropTable | DELETE /v1/{prefix}/namespaces/{namespace}/tables/{table} | Implemented |
| tableExists | HEAD /v1/{prefix}/namespaces/{namespace}/tables/{table} | Implemented |
| unregisterTable | POST /v1/{prefix}/namespaces/{namespace}/tables/{table}/unregister | Implemented |
| loadCredentials | GET /v1/{prefix}/namespaces/{namespace}/tables/{table}/credentials | Implemented |
| signRequest | POST /v1/{prefix}/namespaces/{namespace}/tables/{table}/sign | Implemented |
| renameTable | POST /v1/{prefix}/tables/rename | Implemented |
| reportMetrics | POST /v1/{prefix}/namespaces/{namespace}/tables/{table}/metrics | Implemented |
| commitTransaction | POST /v1/{prefix}/transactions/commit | Implemented |
| listViews | GET /v1/{prefix}/namespaces/{namespace}/views | Implemented |
| createView | POST /v1/{prefix}/namespaces/{namespace}/views | Implemented |
| loadView | GET /v1/{prefix}/namespaces/{namespace}/views/{view} | Implemented |
| replaceView | POST /v1/{prefix}/namespaces/{namespace}/views/{view} | Implemented |
| dropView | DELETE /v1/{prefix}/namespaces/{namespace}/views/{view} | Implemented |
| viewExists | HEAD /v1/{prefix}/namespaces/{namespace}/views/{view} | Implemented |
| renameView | POST /v1/{prefix}/views/rename | Implemented |
| registerView | POST /v1/{prefix}/namespaces/{namespace}/register-view | Implemented |

#### IAM and STS

| Operation | Request | Status |
|---|---|---|
| CreateAccessKey | POST / Action=CreateAccessKey | Implemented |
| DeleteAccessKey | POST / Action=DeleteAccessKey | Implemented |
| ListAccessKeys | POST / Action=ListAccessKeys | Implemented |
| UpdateAccessKey | POST / Action=UpdateAccessKey | Implemented |
| GetAccessKeyLastUsed | POST / Action=GetAccessKeyLastUsed | Implemented |
| CreateUser | POST / Action=CreateUser | Implemented |
| GetUser | POST / Action=GetUser | Implemented |
| ListUsers | POST / Action=ListUsers | Implemented |
| DeleteUser | POST / Action=DeleteUser | Implemented |
| PutUserPolicy | POST / Action=PutUserPolicy | Implemented |
| GetUserPolicy | POST / Action=GetUserPolicy | Implemented |
| ListUserPolicies | POST / Action=ListUserPolicies | Implemented |
| DeleteUserPolicy | POST / Action=DeleteUserPolicy | Implemented |
| CreatePolicy | POST / Action=CreatePolicy | Implemented |
| GetPolicy | POST / Action=GetPolicy | Implemented |
| ListPolicies | POST / Action=ListPolicies | Implemented |
| DeletePolicy | POST / Action=DeletePolicy | Implemented |
| AttachUserPolicy | POST / Action=AttachUserPolicy | Implemented |
| DetachUserPolicy | POST / Action=DetachUserPolicy | Implemented |
| ListAttachedUserPolicies | POST / Action=ListAttachedUserPolicies | Implemented |
| AssumeRole | POST / Action=AssumeRole | Implemented |
| AssumeRoleWithWebIdentity | POST / Action=AssumeRoleWithWebIdentity | Implemented |
| GetSessionToken | POST / Action=GetSessionToken | Implemented |
| GetCallerIdentity | POST / Action=GetCallerIdentity | Implemented |

#### OpenStack Swift

| Operation | Request | Status |
|---|---|---|
| Capabilities | GET /info | Implemented |
| Sign in | GET /auth/v1.0 | Implemented |
| Account show | GET /v1/{account} | Implemented |
| Account metadata | HEAD /v1/{account} | Implemented |
| Account update | POST /v1/{account} | Implemented |
| Bulk delete | POST /v1/{account}?bulk-delete | Implemented |
| Container list | GET /v1/{account}/{container} | Implemented |
| Container metadata | HEAD /v1/{account}/{container} | Implemented |
| Container create | PUT /v1/{account}/{container} | Implemented |
| Container update | POST /v1/{account}/{container} | Implemented |
| Container delete | DELETE /v1/{account}/{container} | Implemented |
| Object read | GET /v1/{account}/{container}/{object} | Implemented |
| Object metadata | HEAD /v1/{account}/{container}/{object} | Implemented |
| Object write | PUT /v1/{account}/{container}/{object} | Implemented |
| Object copy | COPY /v1/{account}/{container}/{object} | Implemented |
| Object update | POST /v1/{account}/{container}/{object} | Implemented |
| Object delete | DELETE /v1/{account}/{container}/{object} | Implemented |

**Collisions** (requests that share an address with S3):

| Target route | Also used by | Resolution |
|---|---|---|
| Bucket and object paths `/{Bucket}` | the program's own top-level paths (`api`, `server`, `users`, `orgs`, `dav`, `auth`, `v1`, `info`) | those bucket names are reserved |
| S3 Tables and S3 Vectors paths | S3 bucket paths | told apart by the service named in the request signature |
| `POST /` IAM and STS actions | none | no collision |
| `GET /` ListBuckets | the homepage | a request in the S3 signed form gets ListBuckets; every other request gets the homepage (AI.md PART 14) |

### Roles & permissions

- Server admin: full control of the server, cluster, keys and every bucket; all admins are equal
- User: owns buckets and access keys within the limits an administrator sets, and sees only their own usage
- Access key: acts for a program through the S3 API or the native API, limited to its permission, buckets, source addresses and rate
- Anonymous: may only read what a bucket or object was explicitly made public, or use a valid pre-signed link

### Data model & sensitivity

- Bucket: name, owner, creation date, access setting, versioning, lock, quota, encryption, website, CORS, lifecycle, replication and notification settings. Owned by a user or an organization. Policies are sensitive.
- Organization: name, members and their roles.
- Custom domain: domain name, owner, target bucket, verification and certificate state.
- Multipart upload: bucket, key, parts, start time. Abandoned uploads expire.
- Temporary credential: identifier, secret, parent key, narrowed permission, expiry. Highly sensitive.
- Object: bucket, key, content, size, type, checksum, metadata, tags, ACL, versions, retention. Owned with its bucket. Content and custom metadata are sensitive.
- Access key: identifier, secret, owner, permission, allowed buckets and addresses, rate limit, expiry, last used. The secret is highly sensitive.
- Node: identity, address, capacity, data directories, state (active, draining, retired, maintenance), site. Site: name, location, priority, bandwidth limit.
- Replication state: what is stored where and what is still behind.
- Table bucket, namespace and table; vector bucket, index and vector. Owned like buckets; contents are sensitive.
- Role and policy: name, allowed actions, who may assume it. Sensitive.
- Managed encryption key: identifier, owner, state, key material or external reference. Highly sensitive.
- Share: target, grantee or link token, permission, expiry, password. Sensitive.
- Tier target: endpoint, bucket, credentials. Highly sensitive.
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
- A single node needs no external service. A cluster uses a shared database and cache; if the database is unreachable, nodes keep serving from their local mirror and sync when it returns (AI.md PART 10)
- Disks are not trusted to keep data intact: everything read is verified
- Cluster nodes and sites talk over authenticated, encrypted channels; a node is trusted only after an administrator admits it
- Identity providers (LDAP, OpenID Connect, SAML): trusted for identity only. If one is unreachable, its sign-ins fail and local administrator sign-in still works
- Notification and webhook targets, backup destinations: untrusted endpoints. Failure is retried and recorded, and never blocks storage operations
- Migration sources: untrusted; everything copied is validated and verified, and their credentials are kept encrypted and removed when the migration ends
- External key services (Vault, AWS KMS): trusted to hold keys. If unreachable, objects under those keys cannot be read or written and the request fails
- File protocol clients (Swift, WebDAV, FTP, SFTP, NFS): untrusted; plain FTP and unencrypted NFS expose credentials and data on the network and are labeled so where enabled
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
| Misuse of the custom script channel | Configured by administrators only, never from request data |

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
| GET, POST /api/{api_version}/shares | User | List or create share links and account shares: target, grantee, expiry, password |
| DELETE /api/{api_version}/shares/{share_id} | Owner | End a share |
| GET, POST /api/{api_version}/encryption-keys | User | List or create managed encryption keys |
| PATCH, DELETE /api/{api_version}/encryption-keys/{encryption_key_id} | Owner | Disable, rotate or schedule deletion |
| GET, POST /api/{api_version}/server/{admin_path}/buckets | Admin | List every bucket; create one |
| GET, PATCH, DELETE /api/{api_version}/server/{admin_path}/buckets/{bucket} | Admin | Read, change or delete any bucket |
| GET, POST /api/{api_version}/server/{admin_path}/keys | Admin | List or create access keys |
| PATCH, DELETE /api/{api_version}/server/{admin_path}/keys/{key_id} | Admin | Change or revoke a key |
| GET, POST /api/{api_version}/server/{admin_path}/storage/tiers | Admin | List or add remote S3 tier targets |
| PATCH, DELETE /api/{api_version}/server/{admin_path}/storage/tiers/{tier_id} | Admin | Change or remove a tier target |
| GET /api/{api_version}/server/{admin_path}/storage/nodes | Admin | List nodes, capacity and state |
| GET, PATCH /api/{api_version}/server/{admin_path}/storage/nodes/{node_id} | Admin | Read a node; set site, capacity, drain, retire or maintenance |
| GET, PATCH /api/{api_version}/server/{admin_path}/storage/layout | Admin | Current layout; preview or apply a change |
| POST /api/{api_version}/server/{admin_path}/storage/scrub | Admin | Start a scrub; returns progress |
| GET, POST /api/{api_version}/server/{admin_path}/storage/migrations | Admin | List or start a copy from an S3 service: endpoint, credentials, buckets |
| GET, DELETE /api/{api_version}/server/{admin_path}/storage/migrations/{migration_id} | Admin | Progress and errors; cancel |
| GET, POST /api/{api_version}/server/{admin_path}/storage/sites | Admin | List or add sites |
| GET, PATCH, DELETE /api/{api_version}/server/{admin_path}/storage/sites/{site_id} | Admin | Read, change or remove a site |
| POST /api/{api_version}/server/{admin_path}/storage/rebalance | Admin | Start rebalancing; returns progress |
| GET, POST /api/{api_version}/server/{admin_path}/alerts | Admin | List or create alert rules |
| PATCH, DELETE /api/{api_version}/server/{admin_path}/alerts/{alert_id} | Admin | Change or delete a rule |

### Page routes

Admin sections added by this project: `buckets` (every bucket and its objects), `keys` (access keys), `storage` (nodes, sites, layout, migrations), `alerts` (alert rules and delivery).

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
| GET /users/shares | Shares | User | GET shares |
| POST /users/shares | Create share | User | target, grantee, expiry, password; POST shares |
| POST /users/shares/{share_id}/delete | End share | Owner | confirm; DELETE share |
| GET /users/encryption-keys | Encryption keys | User | GET encryption-keys |
| POST /users/encryption-keys | Create encryption key | User | name; POST encryption-keys |
| GET /server/{admin_path}/storage/tiers | Tier targets | Admin | GET tiers |
| POST /server/{admin_path}/storage/tiers | Add tier target | Admin | endpoint, bucket, access key, secret; POST tiers |
| GET /server/{admin_path}/buckets | All buckets | Admin | GET buckets |
| POST /server/{admin_path}/buckets | Create bucket | Admin | name, owner, access; POST buckets |
| GET /server/{admin_path}/keys | All access keys | Admin | GET keys |
| POST /server/{admin_path}/keys | Create key | Admin | name, permission, buckets; POST keys |
| GET /server/{admin_path}/storage/nodes | Nodes | Admin | GET nodes |
| POST /server/{admin_path}/storage/nodes/{node_id} | Change node | Admin | site, capacity, state; PATCH node |
| GET /server/{admin_path}/storage/layout | Layout and preview | Admin | GET layout |
| POST /server/{admin_path}/storage/layout | Apply layout | Admin | changes, confirm; PATCH layout |
| GET /server/{admin_path}/storage/migrations | Migrations | Admin | GET migrations |
| POST /server/{admin_path}/storage/migrations | Start migration | Admin | endpoint, access key, secret, buckets; POST migrations |
| GET /server/{admin_path}/storage/sites | Sites | Admin | GET sites |
| POST /server/{admin_path}/storage/sites | Add site | Admin | name, location, priority; POST sites |
| GET /server/{admin_path}/alerts | Alerts | Admin | GET alerts |
| POST /server/{admin_path}/alerts | Create alert | Admin | condition, threshold, destination; POST alerts |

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
