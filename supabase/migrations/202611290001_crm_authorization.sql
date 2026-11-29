-- Plan My Paradise CRM authorization layer.
-- Requires 202611280001_sprint_2_to_5_schema.sql to be applied first.
-- Fail-closed by design: only authenticated active staff with a mapped capability can access rows.
begin;

create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

create or replace function private.has_capability(p_company_id uuid, p_permission_code text)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog
as $$
  select exists (
    select 1
    from public.staff_profiles s
    join public.companies c on c.id = s.company_id and c.is_active
    join public.user_roles ur on ur.user_id = s.id and ur.company_id = s.company_id
    join public.roles r on r.id = ur.role_id and (r.company_id = s.company_id or r.company_id is null)
    join public.role_permissions rp on rp.role_id = r.id
    join public.permissions p on p.id = rp.permission_id
    where s.id = (select auth.uid())
      and s.company_id = p_company_id
      and s.employment_status = 'active'
      and p.code = p_permission_code
  );
$$;

create or replace function private.can_managee_in_team(p_company_id uuid, p_staff_id uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog
as $$
  select exists (
    select 1
    from public.teams t
    join public.team_members tm on tm.team_id = t.id and tm.company_id = t.company_id
    where t.company_id = p_company_id
      and t.manager_id = (select auth.uid())
      and tm.user_id = p_staff_id
      and t.is_active
  );
$$;

create or replace function private.can_access_lead(p_company_id uuid, p_assigned_to uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog
as $$
  select private.has_capability(p_company_id, 'leads.view_all')
      or (
        private.has_capability(p_company_id, 'leads.view_assigned')
        and (
          p_assigned_to = (select auth.uid())
          or private.can_managee_in_team(p_company_id, p_assigned_to)
        )
      );
$$;

revoke all on function private.has_capability(uuid, text) from public, anon;
revoke all on function private.can_managee_in_team(uuid, uuid) from public, anon;
revoke all on function private.can_access_lead(uuid, uuid) from public, anon;
grant execute on function private.has_capability(uuid, text) to authenticated;
grant execute on function private.can_managee_in_team(uuid, uuid) to authenticated;
grant execute on function private.can_access_lead(uuid, uuid) to authenticated;

-- Access foundation: the helper functions above are the only policy path into role mappings.
drop policy if exists companies_read_member on public.companies;
create policy companies_read_member on public.companies for select to authenticated
using (private.has_capability(id, 'company.view') or private.has_capability(id, 'staff.view'));
drop policy if exists companies_update_manager on public.companies;
create policy companies_update_manager on public.companies for update to authenticated
using (private.has_capability(id, 'company.manage'))
with check (private.has_capability(id, 'company.manage'));

drop policy if exists branches_read_staff on public.branches;
create policy branches_read_staff on public.branches for select to authenticated
using (private.has_capability(company_id, 'company.view') or private.has_capability(company_id, 'staff.view'));
drop policy if exists branches_manage on public.branches;
create policy branches_manage on public.branches for all to authenticated
using (private.has_capability(company_id, 'company.manage'))
with check (private.has_capability(company_id, 'company.manage'));

drop policy if exists permissions_read_staff on public.permissions;
create policy permissions_read_staff on public.permissions for select to authenticated
using (exists (select 1 from public.staff_profiles s where s.id = (select auth.uid()) and s.employment_status = 'active'));
drop policy if exists roles_read_staff on public.roles;
create policy roles_read_staff on public.roles for select to authenticated
using (company_id is not null and (private.has_capability(company_id, 'staff.view') or private.has_capability(company_id, 'company.view')));
drop policy if exists roles_manage_access on public.roles;
create policy roles_manage_access on public.roles for all to authenticated
using (company_id is not null and private.has_capability(company_id, 'access.manage'))
with check (company_id is not null and private.has_capability(company_id, 'access.manage'));

drop policy if exists role_permissions_read_access_admin on public.role_permissions;
create policy role_permissions_read_access_admin on public.role_permissions for select to authenticated
using (exists (
  select 1 from public.roles r
  where r.id = role_id and r.company_id is not null
    and private.has_capability(r.company_id, 'access.manage')
));
drop policy if exists role_permissions_manage_access_admin on public.role_permissions;
create policy role_permissions_manage_access_admin on public.role_permissions for all to authenticated
using (exists (
  select 1 from public.roles r where r.id = role_id and r.company_id is not null
    and private.has_capability(r.company_id, 'access.manage')
))
with check (exists (
  select 1 from public.roles r where r.id = role_id and r.company_id is not null
    and private.has_capability(r.company_id, 'access.manage')
));

drop policy if exists staff_profiles_read_self_or_manager on public.staff_profiles;
create policy staff_profiles_read_self_or_manager on public.staff_profiles for select to authenticated
using (id = (select auth.uid()) or private.has_capability(company_id, 'staff.view'));
drop policy if exists staff_profiles_manage on public.staff_profiles;
create policy staff_profiles_manage on public.staff_profiles for all to authenticated
using (private.has_capability(company_id, 'staff.manage'))
with check (private.has_capability(company_id, 'staff.manage'));

drop policy if exists user_roles_read_self_or_admin on public.user_roles;
create policy user_roles_read_self_or_admin on public.user_roles for select to authenticated
using (user_id = (select auth.uid()) or private.has_capability(company_id, 'access.manage'));
drop policy if exists user_roles_manage_admin on public.user_roles;
create policy user_roles_manage_admin on public.user_roles for all to authenticated
using (private.has_capability(company_id, 'access.manage'))
with check (private.has_capability(company_id, 'access.manage'));

drop policy if exists teams_read_scoped on public.teams;
create policy teams_read_scoped on public.teams for select to authenticated
using (private.has_capability(company_id, 'staff.view') or manager_id = (select auth.uid()));
drop policy if exists teams_manage on public.teams;
create policy teams_manage on public.teams for all to authenticated
using (private.has_capability(company_id, 'staff.manage'))
with check (private.has_capability(company_id, 'staff.manage'));

drop policy if exists team_members_read_scoped on public.team_members;
create policy team_members_read_scoped on public.team_members for select to authenticated
using (user_id = (select auth.uid()) or private.has_capability(company_id, 'staff.view')
  or private.can_managee_in_team(company_id, user_id));
drop policy if exists team_members_manage on public.team_members;
create policy team_members_manage on public.team_members for all to authenticated
using (private.has_capability(company_id, 'staff.manage'))
with check (private.has_capability(company_id, 'staff.manage'));

-- Customer and lead workspaces.
drop policy if exists customers_read on public.customers;
create policy customers_read on public.customers for select to authenticated
using (private.has_capability(company_id, 'customers.view'));
drop policy if exists customers_insert on public.customers;
create policy customers_insert on public.customers for insert to authenticated
with check (private.has_capability(company_id, 'customers.manage') and (created_by is null or created_by = (select auth.uid())));
drop policy if exists customers_update on public.customers;
create policy customers_update on public.customers for update to authenticated
using (private.has_capability(company_id, 'customers.manage'))
with check (private.has_capability(company_id, 'customers.manage'));

drop policy if exists leads_read_scoped on public.leads;
create policy leads_read_scoped on public.leads for select to authenticated
using (private.can_access_lead(company_id, assigned_to));
drop policy if exists leads_insert on public.leads;
create policy leads_insert on public.leads for insert to authenticated
with check (private.has_capability(company_id, 'leads.create') and (created_by is null or created_by = (select auth.uid())));
drop policy if exists leads_update_scoped on public.leads;
create policy leads_update_scoped on public.leads for update to authenticated
using (private.has_capability(company_id, 'leads.update_assigned') and private.can_access_lead(company_id, assigned_to))
with check (private.has_capability(company_id, 'leads.update_assigned') and private.can_access_lead(company_id, assigned_to));

drop policy if exists lead_activities_read_scoped on public.lead_activities;
create policy lead_activities_read_scoped on public.lead_activities for select to authenticated
using (exists (select 1 from public.leads l where l.id = lead_id and l.company_id = lead_activities.company_id
  and private.can_access_lead(l.company_id, l.assigned_to)));
drop policy if exists lead_activities_insert_scoped on public.lead_activities;
create policy lead_activities_insert_scoped on public.lead_activities for insert to authenticated
with check (performed_by = (select auth.uid()) and exists (
  select 1 from public.leads l where l.id = lead_id and l.company_id = company_id
  and private.can_access_lead(l.company_id, l.assigned_to)
));

-- Quotes and itineraries inherit scope from their parent records.
drop policy if exists quotes_read_scoped on public.quotes;
create policy quotes_read_scoped on public.quotes for select to authenticated
using (private.has_capability(company_id, 'quotes.view') and
  (lead_id is null or exists (select 1 from public.leads l where l.id = lead_id and l.company_id = company_id
    and private.can_access_lead(l.company_id, l.assigned_to))));
drop policy if exists quotes_insert on public.quotes;
create policy quotes_insert on public.quotes for insert to authenticated
with check (private.has_capability(company_id, 'quotes.create') and (created_by is null or created_by = (select auth.uid())));
drop policy if exists quotes_update on public.quotes;
create policy quotes_update on public.quotes for update to authenticated
using (private.has_capability(company_id, 'quotes.create') or private.has_capability(company_id, 'quotes.approve'))
with check (private.has_capability(company_id, 'quotes.create') or private.has_capability(company_id, 'quotes.approve'));

drop policy if exists quote_items_read on public.quote_items;
create policy quote_items_read on public.quote_items for select to authenticated
using (exists (select 1 from public.quotes q where q.id = quote_id
  and private.has_capability(q.company_id, 'quotes.view')));
drop policy if exists quote_items_write on public.quote_items;
create policy quote_items_write on public.quote_items for all to authenticated
using (exists (select 1 from public.quotes q where q.id = quote_id
  and private.has_capability(q.company_id, 'quotes.create') and q.status = 'Draft'))
with check (exists (select 1 from public.quotes q where q.id = quote_id
  and private.has_capability(q.company_id, 'quotes.create') and q.status = 'Draft'));

drop policy if exists itineraries_read on public.itineraries;
create policy itineraries_read on public.itineraries for select to authenticated
using ((private.has_capability(company_id, 'bookings.view') and (booking_id is not null or quote_id is null))
  or (quote_id is not null and exists (select 1 from public.quotes q where q.id = quote_id
    and q.company_id = itineraries.company_id and private.has_capability(q.company_id, 'quotes.view'))));
drop policy if exists itineraries_write on public.itineraries;
create policy itineraries_write on public.itineraries for all to authenticated
using (private.has_capability(company_id, 'bookings.manage') or private.has_capability(company_id, 'quotes.create'))
with check (private.has_capability(company_id, 'bookings.manage') or private.has_capability(company_id, 'quotes.create'));

drop policy if exists itinerary_days_read on public.itinerary_days;
create policy itinerary_days_read on public.itinerary_days for select to authenticated
using (exists (select 1 from public.itineraries i where i.id = itinerary_id
  and (private.has_capability(i.company_id, 'bookings.view') or private.has_capability(i.company_id, 'quotes.view'))));
drop policy if exists itinerary_days_write on public.itinerary_days;
create policy itinerary_days_write on public.itinerary_days for all to authenticated
using (exists (select 1 from public.itineraries i where i.id = itinerary_id
  and (private.has_capability(i.company_id, 'bookings.manage') or private.has_capability(i.company_id, 'quotes.create'))))
with check (exists (select 1 from public.itineraries i where i.id = itinerary_id
  and (private.has_capability(i.company_id, 'bookings.manage') or private.has_capability(i.company_id, 'quotes.create'))));

-- Suppliers and booking operations.
drop policy if exists suppliers_read on public.suppliers;
create policy suppliers_read on public.suppliers for select to authenticated
using (private.has_capability(company_id, 'suppliers.view'));
drop policy if exists suppliers_write on public.suppliers;
create policy suppliers_write on public.suppliers for all to authenticated
using (private.has_capability(company_id, 'suppliers.manage'))
with check (private.has_capability(company_id, 'suppliers.manage'));

drop policy if exists supplier_contacts_read on public.supplier_contacts;
create policy supplier_contacts_read on public.supplier_contacts for select to authenticated
using (exists (select 1 from public.suppliers s where s.id = supplier_id
  and private.has_capability(s.company_id, 'suppliers.view')));
drop policy if exists supplier_contacts_write on public.supplier_contacts;
create policy supplier_contacts_write on public.supplier_contacts for all to authenticated
using (exists (select 1 from public.suppliers s where s.id = supplier_id
  and private.has_capability(s.company_id, 'suppliers.manage')))
with check (exists (select 1 from public.suppliers s where s.id = supplier_id
  and private.has_capability(s.company_id, 'suppliers.manage')));

drop policy if exists bookings_read on public.bookings;
create policy bookings_read on public.bookings for select to authenticated
using (private.has_capability(company_id, 'bookings.view'));
drop policy if exists bookings_write on public.bookings;
create policy bookings_write on public.bookings for all to authenticated
using (private.has_capability(company_id, 'bookings.manage'))
with check (private.has_capability(company_id, 'bookings.manage'));

drop policy if exists booking_services_read on public.booking_services;
create policy booking_services_read on public.booking_services for select to authenticated
using (exists (select 1 from public.bookings b where b.id = booking_id
  and private.has_capability(b.company_id, 'bookings.view')));
drop policy if exists booking_services_write on public.booking_services;
create policy booking_services_write on public.booking_services for all to authenticated
using (exists (select 1 from public.bookings b where b.id = booking_id
  and private.has_capability(b.company_id, 'bookings.manage')))
with check (exists (select 1 from public.bookings b where b.id = booking_id
  and private.has_capability(b.company_id, 'bookings.manage')));

-- Finance maker/checker: preparers can edit drafts; another authorized user can approve.
drop policy if exists finance_read on public.financial_transactions;
create policy finance_read on public.financial_transactions for select to authenticated
using (private.has_capability(company_id, 'finance.view'));
drop policy if exists finance_prepare on public.financial_transactions;
create policy finance_prepare on public.financial_transactions for insert to authenticated
with check (private.has_capability(company_id, 'finance.prepare') and prepared_by = (select auth.uid())
  and approved_by is null and status in ('Draft','Pending Approval'));
drop policy if exists finance_edit_own_draft on public.financial_transactions;
create policy finance_edit_own_draft on public.financial_transactions for update to authenticated
using (private.has_capability(company_id, 'finance.prepare') and prepared_by = (select auth.uid()) and status = 'Draft')
with check (private.has_capability(company_id, 'finance.prepare') and prepared_by = (select auth.uid())
  and approved_by is null and status in ('Draft','Pending Approval'));
drop policy if exists finance_approve_separate_user on public.financial_transactions;
create policy finance_approve_separate_user on public.financial_transactions for update to authenticated
using (private.has_capability(company_id, 'finance.approve') and status = 'Pending Approval'
  and prepared_by <> (select auth.uid()))
with check (private.has_capability(company_id, 'finance.approve') and status = 'Approved'
  and approved_by = (select auth.uid()) and prepared_by <> (select auth.uid()));

drop policy if exists tasks_read_scoped on public.tasks;
create policy tasks_read_scoped on public.tasks for select to authenticated
using (assigned_to = (select auth.uid()) or private.has_capability(company_id, 'staff.view')
  or private.has_capability(company_id, 'company.manage'));
drop policy if exists tasks_insert on public.tasks;
create policy tasks_insert on public.tasks for insert to authenticated
with check (private.has_capability(company_id, 'staff.view') and (created_by is null or created_by = (select auth.uid())));
drop policy if exists tasks_update_scoped on public.tasks;
create policy tasks_update_scoped on public.tasks for update to authenticated
using (assigned_to = (select auth.uid()) or private.has_capability(company_id, 'staff.manage'))
with check (assigned_to = (select auth.uid()) or private.has_capability(company_id, 'staff.manage'));

drop policy if exists approvals_read_scoped on public.approval_requests;
create policy approvals_read_scoped on public.approval_requests for select to authenticated
using (requested_by = (select auth.uid()) or assigned_approver = (select auth.uid())
  or private.has_capability(company_id, 'finance.approve') or private.has_capability(company_id, 'quotes.approve'));
drop policy if exists approvals_insert_self on public.approval_requests;
create policy approvals_insert_self on public.approval_requests for insert to authenticated
with check (requested_by = (select auth.uid()) and status = 'Pending'
  and (decided_by is null));
drop policy if exists approvals_decide_other on public.approval_requests;
create policy approvals_decide_other on public.approval_requests for update to authenticated
using (status = 'Pending' and requested_by <> (select auth.uid())
  and (assigned_approver = (select auth.uid()) or private.has_capability(company_id, 'finance.approve')
    or private.has_capability(company_id, 'quotes.approve')))
with check (status in ('Approved','Rejected') and decided_by = (select auth.uid())
  and requested_by <> (select auth.uid()));

drop policy if exists exchange_rates_read on public.exchange_rates;
create policy exchange_rates_read on public.exchange_rates for select to authenticated
using (private.has_capability(company_id, 'finance.view') or private.has_capability(company_id, 'quotes.view'));
drop policy if exists exchange_rates_write on public.exchange_rates;
create policy exchange_rates_write on public.exchange_rates for all to authenticated
using (private.has_capability(company_id, 'finance.prepare'))
with check (private.has_capability(company_id, 'finance.prepare'));

drop policy if exists documents_read_scoped on public.documents;
create policy documents_read_scoped on public.documents for select to authenticated
using (
  (sensitivity = 'Restricted' and private.has_capability(company_id, 'documents.view_restricted'))
  or (sensitivity <> 'Restricted' and (
    (customer_id is not null and private.has_capability(company_id, 'customers.view'))
    or (lead_id is not null and exists (select 1 from public.leads l where l.id = lead_id
      and l.company_id = documents.company_id and private.can_access_lead(l.company_id, l.assigned_to)))
    or (quote_id is not null and private.has_capability(company_id, 'quotes.view'))
    or (booking_id is not null and private.has_capability(company_id, 'bookings.view'))
    or (supplier_id is not null and private.has_capability(company_id, 'suppliers.view'))
    or (financial_transaction_id is not null and private.has_capability(company_id, 'finance.view'))
  ))
);
drop policy if exists documents_insert_scoped on public.documents;
create policy documents_insert_scoped on public.documents for insert to authenticated
with check (uploaded_by = (select auth.uid()) and sensitivity <> 'Restricted'
  and (private.has_capability(company_id, 'customers.manage')
    or private.has_capability(company_id, 'leads.create')
    or private.has_capability(company_id, 'quotes.create')
    or private.has_capability(company_id, 'bookings.manage')
    or private.has_capability(company_id, 'suppliers.manage')
    or private.has_capability(company_id, 'finance.prepare')));

-- Explicit Data API privileges for authenticated users only; RLS remains the row-level gate.
grant select, insert, update on public.customers, public.leads, public.lead_activities,
  public.quotes, public.quote_items, public.itineraries, public.itinerary_days,
  public.suppliers, public.supplier_contacts, public.bookings, public.booking_services,
  public.financial_transactions, public.tasks, public.approval_requests, public.exchange_rates,
  public.documents to authenticated;
grant select, insert, update on public.companies, public.branches, public.staff_profiles,
  public.roles, public.permissions, public.user_roles, public.role_permissions,
  public.teams, public.team_members to authenticated;
revoke all on all tables in schema public from anon;

-- Idempotent role-permission seed based on the documented least-privilege matrix.
with grants(role_code, permission_code) as (
  values
  ('ceo','company.view'),('ceo','company.manage'),('ceo','staff.view'),('ceo','staff.manage'),('ceo','access.manage'),
  ('ceo','leads.view_all'),('ceo','leads.view_assigned'),('ceo','leads.create'),('ceo','leads.update_assigned'),
  ('ceo','customers.view'),('ceo','customers.manage'),('ceo','quotes.view'),('ceo','quotes.create'),('ceo','quotes.approve'),
  ('ceo','bookings.view'),('ceo','bookings.manage'),('ceo','suppliers.view'),('ceo','suppliers.manage'),
  ('ceo','finance.view'),('ceo','finance.prepare'),('ceo','finance.approve'),('ceo','finance.post'),
  ('ceo','documents.view_restricted'),('ceo','reports.view'),('ceo','system.manage'),
  ('managing_director','company.view'),('managing_director','company.manage'),('managing_director','staff.view'),
  ('managing_director','leads.view_all'),('managing_director','leads.view_assigned'),('managing_director','leads.create'),('managing_director','leads.update_assigned'),
  ('managing_director','customers.view'),('managing_director','customers.manage'),('managing_director','quotes.view'),('managing_director','quotes.create'),('managing_director','quotes.approve'),
  ('managing_director','bookings.view'),('managing_director','bookings.manage'),('managing_director','suppliers.view'),('managing_director','suppliers.manage'),
  ('managing_director','finance.view'),('managing_director','finance.prepare'),('managing_director','finance.approve'),('managing_director','finance.post'),('managing_director','reports.view'),
  ('manager','staff.view'),('manager','leads.view_assigned'),('manager','leads.create'),('manager','leads.update_assigned'),
  ('manager','customers.view'),('manager','customers.manage'),('manager','quotes.view'),('manager','quotes.create'),
  ('manager','bookings.view'),('manager','bookings.manage'),('manager','suppliers.view'),('manager','suppliers.manage'),('manager','reports.view'),
  ('sales','leads.view_assigned'),('sales','leads.create'),('sales','leads.update_assigned'),
  ('sales','customers.view'),('sales','customers.manage'),('sales','quotes.view'),('sales','quotes.create'),
  ('operations','customers.view'),('operations','bookings.view'),('operations','bookings.manage'),('operations','suppliers.view'),('operations','suppliers.manage'),
  ('accounts','finance.view'),('accounts','finance.prepare'),('accounts','reports.view'),
  ('read_only','company.view')
)
insert into public.role_permissions(role_id, permission_id)
select r.id, p.id
from grants g
join public.roles r on r.code = g.role_code
join public.permissions p on p.code = g.permission_code
where r.company_id = '61430248-9dc4-4eb1-93b8-c6efb4dedc9d'::uuid
on conflict (role_id, permission_id) do nothing;


-- One-time founder onboarding: the first invited MD account is allow-listed by email.
-- This trigger runs only on Auth user creation and cannot be called from the Data API.
create or replace function private.bootstrap_first_managing_director()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog
as $bootstrap$
declare
  v_company_id uuid := '61430248-9dc4-4eb1-93b8-c6efb4dedc9d'::uuid;
  v_role_id uuid;
begin
  if lower(coalesce(new.email, '')) <> 'arvindpratapsinghs138@gmail.com' then
    return new;
  end if;

  if exists (select 1 from public.staff_profiles where id = new.id) then
    return new;
  end if;

  select id into v_role_id
  from public.roles
  where company_id = v_company_id and code = 'managing_director'
  limit 1;

  if v_role_id is null then
    raise exception 'Managing Director role is not configured for this company';
  end if;

  insert into public.staff_profiles
    (id, company_id, full_name, work_email, job_title, employment_status, joined_on)
  values
    (new.id, v_company_id, 'Dr. Arvind Pratap', lower(new.email),
     'Co-Founder & Managing Director', 'active', current_date)
  on conflict (id) do nothing;

  insert into public.user_roles (company_id, user_id, role_id, assigned_by)
  values (v_company_id, new.id, v_role_id, new.id)
  on conflict do nothing;

  return new;
end;
$bootstrap$;

revoke all on function private.bootstrap_first_managing_director() from public, anon, authenticated;
drop trigger if exists on_auth_user_created_bootstrap_pmp_md on auth.users;
create trigger on_auth_user_created_bootstrap_pmp_md
after insert on auth.users
for each row execute function private.bootstrap_first_managing_director();

-- Supporting indexes for policy joins and foreign-key lookups.
create index if not exists role_permissions_permission_idx on public.role_permissions(permission_id);
create index if not exists staff_profiles_branch_id_idx on public.staff_profiles(branch_id);
create index if not exists team_members_company_id_idx on public.team_members(company_id);
create index if not exists team_members_added_by_idx on public.team_members(added_by);
create index if not exists teams_manager_id_idx on public.teams(manager_id);
create index if not exists user_roles_role_id_idx on public.user_roles(role_id);
create index if not exists user_roles_assigned_by_idx on public.user_roles(assigned_by);

commit;
