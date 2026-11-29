-- Safe, read-only smoke checks after applying all CRM migrations.
-- Run as the database owner in Supabase SQL Editor.
select
  (select count(*) from pg_tables where schemaname='public' and rowsecurity) as rls_enabled_public_tables,
  (select count(*) from pg_policies where schemaname='public') as public_rls_policies,
  (select count(*) from public.role_permissions) as seeded_role_permission_grants,
  (select count(*) from public.staff_profiles) as onboarded_staff_count,
  (select count(*) from information_schema.triggers where trigger_schema='auth'
    and trigger_name='on_auth_user_created_bootstrap_pmp_md') as founder_auth_trigger_count,
  (select count(*) from information_schema.triggers where trigger_schema='public'
    and trigger_name like '%_audit_log') / 3 as audit_trigger_count,
  (select count(*) from storage.buckets where id='pmp-private-documents' and public=false) as private_document_bucket_count;

-- anon must not have table-level SELECT on CRM data.
select has_table_privilege('anon','public.leads','SELECT') as anon_can_select_leads;

-- Simulated authenticated role without a JWT identity must see zero lead rows.
begin;
set local role authenticated;
select count(*) as rows_visible_without_auth_uid from public.leads;
rollback;

-- Maker/checker invariant is also backed by a table CHECK constraint.
select conname, pg_get_constraintdef(oid) as definition
from pg_constraint
where conrelid='public.financial_transactions'::regclass
  and conname like '%check%';
