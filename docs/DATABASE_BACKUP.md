# Database Backup & Recovery Guide

This guide documents PostgreSQL backup, point-in-time recovery (PITR), and restore verification procedures for StellarSend Backend.

## Automated Logical Backups (`pg_dump`)

Run scheduled compressed dumps against `DATABASE_URL`:

```bash
# Create a timestamped custom-format backup
pg_dump --format=custom --no-owner --no-acl "$DATABASE_URL" \
  --file="stellarsend_$(date -u +%Y%m%dT%H%M%SZ).dump"
```

### Recommended Retention Policy

- **Daily backups:** Retain for 14 days
- **Weekly backups:** Retain for 8 weeks
- **Monthly backups:** Retain for 12 months
- Store encrypted backups off-host (e.g., S3/GCS with server-side encryption and object versioning enabled).

## Restoring from Backup (`pg_restore`)

1. Provision a clean target database and ensure `sqlx` migrations match the backup's schema version:
   ```bash
   createdb stellarsend_restore
   pg_restore --no-owner --no-acl --dbname="postgresql://.../stellarsend_restore" stellarsend_20261221T000000Z.dump
   ```
2. Verify row counts and recent records across core tables (`users`, `payments`, `contacts`, `subscriptions`, `escrows`).
3. Run `sqlx migrate info` to confirm migration history consistency before switching application traffic.

## Point-in-Time Recovery (PITR)

For production environments using continuous WAL archiving (`archive_mode = on`):

1. Restore the latest base backup (`pg_basebackup`).
2. Configure `recovery_target_time` in `postgresql.conf` and create `recovery.signal`.
3. Start PostgreSQL and verify `pg_is_in_recovery()` completes before promoting the instance (`pg_ctl promote`).

## Disaster Recovery Drill

Test restores into an isolated staging database at least monthly to validate backup integrity, decryption keys, and RTO/RPO targets.
