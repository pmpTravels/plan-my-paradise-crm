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


-- Synthetic cross-company relationship test. Everything is rolled back.
begin;
do $tenant_test$
declare c1 uuid; c2 uuid; customer_a uuid; customer_b uuid; rejected boolean := false;
begin
  insert into public.companies(legal_name,display_name,slug) values ('PMP Test A','PMP Test A','pmp-test-a-'||gen_random_uuid()) returning id into c1;
  insert into public.companies(legal_name,display_name,slug) values ('PMP Test B','PMP Test B','pmp-test-b-'||gen_random_uuid()) returning id into c2;
  insert into public.customers(company_id,full_name) values(c1,'Synthetic A') returning id into customer_a;
  insert into public.customers(company_id,full_name) values(c2,'Synthetic B') returning id into customer_b;
  begin
    insert into public.leads(company_id,customer_id,customer_name,destination) values(c1,customer_b,'Cross-tenant','Test');
  exception when others then
    if sqlerrm like 'Lead customer must belong to the same company%' then rejected := true; else raise; end if;
  end;
  if not rejected then raise exception 'Cross-company lead/customer relationship was not rejected'; end if;
  insert into public.leads(company_id,customer_id,customer_name,destination) values(c1,customer_a,'Same-tenant','Test');
end;
$tenant_test$;
rollback;


-- Double-entry ledger hardening.
select
  (select count(*) from pg_tables where schemaname='public' and tablename in ('chart_of_accounts','journal_entries','journal_lines') and rowsecurity) as ledger_rls_tables,
  (select count(*) from public.chart_of_accounts) as seeded_chart_accounts,
  (select count(*) from pg_trigger where tgname in ('journal_entries_immutable','journal_lines_immutable') and not tgisinternal) as immutable_ledger_triggers,
  has_table_privilege('anon','public.journal_entries','SELECT') as anon_can_read_ledger,
  has_table_privilege('authenticated','public.journal_entries','INSERT') as authenticated_can_insert_ledger,
  has_function_privilege('anon','public.post_financial_transaction(uuid,text,text)','EXECUTE') as anon_can_post_ledger,
  has_function_privilege('authenticated','public.post_financial_transaction(uuid,text,text)','EXECUTE') as authenticated_can_call_post_rpc;

-- Sensitive operations must require AAL2 in restrictive policies.
select tablename,policyname,permissive,cmd
from pg_policies
where schemaname='public' and policyname like '%aal2%'
order by tablename,policyname;

-- Finance journal integrity: every entry must net to zero.
select e.id,e.description,
       coalesce(sum(l.debit_inr),0) as total_debits_inr,
       coalesce(sum(l.credit_inr),0) as total_credits_inr,
       coalesce(sum(l.debit_inr),0)-coalesce(sum(l.credit_inr),0) as difference_inr
from public.journal_entries e
left join public.journal_lines l on l.journal_entry_id=e.id
group by e.id,e.description
having coalesce(sum(l.debit_inr),0)<>coalesce(sum(l.credit_inr),0);
