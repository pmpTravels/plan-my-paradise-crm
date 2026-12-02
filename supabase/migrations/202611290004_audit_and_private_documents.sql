-- Audit trail, automatic timestamps and private document storage.
begin;

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  actor_id uuid references auth.users(id),
  table_name text not null,
  record_id uuid,
  operation text not null check (operation in ('INSERT','UPDATE','DELETE')),
  occurred_at timestamptz not null default now(),
  request_id text
);
alter table public.audit_logs enable row level security;
grant select on public.audit_logs to authenticated;
drop policy if exists audit_logs_read_ceo on public.audit_logs;
create policy audit_logs_read_ceo on public.audit_logs for select to authenticated
using (private.has_capability(company_id, 'system.manage'));
create index if not exists audit_logs_company_time_idx on public.audit_logs(company_id, occurred_at desc);
create index if not exists audit_logs_record_idx on public.audit_logs(table_name, record_id, occurred_at desc);

create or replace function private.touch_updated_at()
returns trigger
language plpgsql
set search_path = pg_catalog
as $touch$
begin
  new.updated_at := now();
  return new;
end;
$touch$;

create or replace function private.audit_row_change()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog
as $audit$
declare
  v_row jsonb;
  v_company_id uuid;
  v_record_id uuid;
begin
  if TG_OP = 'DELETE' then v_row := to_jsonb(OLD); else v_row := to_jsonb(NEW); end if;
  if TG_TABLE_NAME = 'companies' then
    v_company_id := nullif(v_row->>'id','')::uuid;
  else
    v_company_id := nullif(v_row->>'company_id','')::uuid;
  end if;
  v_record_id := nullif(v_row->>'id','')::uuid;
  if v_company_id is not null then
    insert into public.audit_logs(company_id, actor_id, table_name, record_id, operation, request_id)
    values (v_company_id, (select auth.uid()), TG_TABLE_NAME, v_record_id, TG_OP,
      nullif(current_setting('request.headers', true), '')::jsonb->>'x-request-id');
  end if;
  if TG_OP = 'DELETE' then return OLD; else return NEW; end if;
end;
$audit$;

revoke all on function private.touch_updated_at() from public, anon, authenticated;
revoke all on function private.audit_row_change() from public, anon, authenticated;

drop trigger if exists companies_touch_updated_at on public.companies;
create trigger companies_touch_updated_at before update on public.companies for each row execute function private.touch_updated_at();
drop trigger if exists branches_touch_updated_at on public.branches;
create trigger branches_touch_updated_at before update on public.branches for each row execute function private.touch_updated_at();
drop trigger if exists staff_profiles_touch_updated_at on public.staff_profiles;
create trigger staff_profiles_touch_updated_at before update on public.staff_profiles for each row execute function private.touch_updated_at();
drop trigger if exists teams_touch_updated_at on public.teams;
create trigger teams_touch_updated_at before update on public.teams for each row execute function private.touch_updated_at();
drop trigger if exists customers_touch_updated_at on public.customers;
create trigger customers_touch_updated_at before update on public.customers for each row execute function private.touch_updated_at();
drop trigger if exists leads_touch_updated_at on public.leads;
create trigger leads_touch_updated_at before update on public.leads for each row execute function private.touch_updated_at();
drop trigger if exists suppliers_touch_updated_at on public.suppliers;
create trigger suppliers_touch_updated_at before update on public.suppliers for each row execute function private.touch_updated_at();
drop trigger if exists bookings_touch_updated_at on public.bookings;
create trigger bookings_touch_updated_at before update on public.bookings for each row execute function private.touch_updated_at();

do $audit_triggers$
declare t text;
begin
  foreach t in array array['companies','branches','staff_profiles','user_roles','leads','lead_activities',
    'customers','quotes','bookings','suppliers','financial_transactions','approval_requests','tasks','teams']
  loop
    execute format('drop trigger if exists %I on public.%I', t || '_audit_log', t);
    execute format('create trigger %I after insert or update or delete on public.%I for each row execute function private.audit_row_change()', t || '_audit_log', t);
  end loop;
end;
$audit_triggers$;

-- Private bucket. Object paths must be company UUID / uploader UUID / file name.
insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values ('pmp-private-documents','pmp-private-documents',false,26214400,
  array['application/pdf','image/jpeg','image/png','image/webp']::text[])
on conflict (id) do update set public=false, file_size_limit=excluded.file_size_limit,
  allowed_mime_types=excluded.allowed_mime_types;

drop policy if exists pmp_documents_read on storage.objects;
create policy pmp_documents_read on storage.objects for select to authenticated
using (bucket_id = 'pmp-private-documents' and exists (
  select 1 from public.documents d where d.storage_path = name
));
drop policy if exists pmp_documents_upload on storage.objects;
create policy pmp_documents_upload on storage.objects for insert to authenticated
with check (
  bucket_id = 'pmp-private-documents'
  and exists (
    select 1 from public.staff_profiles s
    where s.id = (select auth.uid())
      and s.employment_status = 'active'
      and split_part(name,'/',1) = s.company_id::text
      and split_part(name,'/',2) = s.id::text
      and (
        private.has_capability(s.company_id,'customers.manage')
        or private.has_capability(s.company_id,'leads.create')
        or private.has_capability(s.company_id,'quotes.create')
        or private.has_capability(s.company_id,'bookings.manage')
        or private.has_capability(s.company_id,'suppliers.manage')
        or private.has_capability(s.company_id,'finance.prepare')
        or private.has_capability(s.company_id,'documents.view_restricted')
      )
  )
);

drop policy if exists documents_insert_scoped on public.documents;
create policy documents_insert_scoped on public.documents for insert to authenticated
with check (uploaded_by = (select auth.uid()) and (
  (sensitivity = 'Restricted' and private.has_capability(company_id,'documents.view_restricted'))
  or (sensitivity <> 'Restricted' and (
    private.has_capability(company_id,'customers.manage')
    or private.has_capability(company_id,'leads.create')
    or private.has_capability(company_id,'quotes.create')
    or private.has_capability(company_id,'bookings.manage')
    or private.has_capability(company_id,'suppliers.manage')
    or private.has_capability(company_id,'finance.prepare')
  ))
));

commit;
