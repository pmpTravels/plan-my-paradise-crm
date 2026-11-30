# Backup and restore runbook

## Current plan limitation
The connected Supabase project is on the Free plan. Supabase does not provide automatic daily database backups or Point-in-Time Recovery on Free. The project owner must create and store manual off-site exports regularly. Storage file contents are not included in database dumps. See the official [Database Backups guide](https://supabase.com/docs/guides/platform/backups) and [CLI backup/restore guide](https://supabase.com/docs/guides/platform/migrating-within-supabase/backup-restore).

## Manual backup (recommended weekly, and before every migration)
Run on a trusted computer. Never put database passwords, connection strings, dumps, passport scans or customer data in this Git repository.

1. Install the Supabase CLI and Docker Desktop. Use the official current CLI installation guide.
2. In Supabase Dashboard → Connect, copy the Session Pooler connection string. Store it in a local environment variable named `SUPABASE_DB_URL`; do not paste it into chat or commit it.
3. Create a dated directory outside the repository, e.g. `pmp-backups/2026-11-30/`.
4. Export database roles, schema and data separately:

```bash
supabase db dump --remote="$SUPABASE_DB_URL" -f roles.sql --role-only
supabase db dump --remote="$SUPABASE_DB_URL" -f schema.sql
supabase db dump --remote="$SUPABASE_DB_URL" -f data.sql --use-copy --data-only -x "storage.buckets_vectors" -x "storage.vector_indexes"
```

5. Encrypt the backup directory using a strong encryption tool and store a second copy in an access-controlled off-site location. Keep the encryption key separate from the backup.
6. Record the backup date, project reference, CLI version, and a checksum. Do not store the connection string or encryption key in the record.

## Storage files and Auth
- Database dumps do not contain binary files stored through Supabase Storage. Back up private bucket objects separately using a trusted, access-controlled process. Preserve object paths and metadata.
- Supabase-managed Auth/Storage schemas and project-level Auth settings are not fully represented by the logical database dump. Keep a secure record of Auth settings, redirect URLs, MFA policy, Edge Function configuration and API-key rotation procedures. Never export or share user passwords.
- Do not put private customer, passport, visa, ticket or payment documents into GitHub, public object storage or a public backup.

## Restore drill
1. Restore into a separate, empty recovery project first—not the live project.
2. Follow the official Supabase CLI restore guide for roles, schema and data, and review default privileges before restoring.
3. Reconfigure Auth settings, Edge Functions, Storage bucket settings and policies in the recovery project.
4. Restore private Storage objects from the separately encrypted file backup.
5. Verify row counts, RLS policies, role grants, ledger balance, signed document access and a test login.
6. Only after a successful drill should a production restore be considered. A restore can cause downtime and replace current database state.

## Operational cadence
- Weekly manual database export while on Free plan.
- Before every schema migration, deployment or bulk import.
- Quarterly restore drill into a separate project.
- Daily backup cadence and automated backups require a separate approved solution; do not add paid services without owner approval.
