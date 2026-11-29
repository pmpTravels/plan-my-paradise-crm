-- Read-only RLS and access-control preflight checks.
-- Safe to run in SQL Editor; this file does not alter database objects.

-- 1. Confirm RLS is enabled on every public table.
select schemaname, tablename, rowsecurity
from pg_tables
where schemaname = 'public'
order by tablename;

-- 2. Inspect existing policies.
select schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
from pg_policies
where schemaname = 'public'
order by tablename, policyname;

-- 3. Confirm role catalogue and current role assignments.
select r.code, r.name, count(rp.permission_id) as granted_permissions
from public.roles r
left join public.role_permissions rp on rp.role_id = r.id
group by r.id, r.code, r.name
order by r.code;

select count(*) as staff_profiles_count from public.staff_profiles;
select count(*) as user_role_assignments_count from public.user_roles;

-- 4. Inspect public-schema API privileges. This is not a substitute for RLS.
select table_name, grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and grantee in ('anon', 'authenticated')
order by table_name, grantee, privilege_type;

-- 5. Check whether any of the proposed business tables already exist.
select table_name
from information_schema.tables
where table_schema = 'public'
  and table_name in (
    'customers','leads','lead_activities','quotes','quote_items',
    'itineraries','itinerary_days','suppliers','supplier_contacts',
    'bookings','booking_services','financial_transactions','tasks',
    'approval_requests','exchange_rates','documents'
  )
order by table_name;
