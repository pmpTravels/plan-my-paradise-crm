-- Remove SELECT overlap from write policies and add FK-covering indexes.
begin;

drop policy if exists branches_manage on public.branches;
create policy branches_insert_manage on public.branches for insert to authenticated
with check (private.has_capability(company_id, 'company.manage'));
create policy branches_update_manage on public.branches for update to authenticated
using (private.has_capability(company_id, 'company.manage'))
with check (private.has_capability(company_id, 'company.manage'));

drop policy if exists roles_manage_access on public.roles;
create policy roles_insert_access_admin on public.roles for insert to authenticated
with check (company_id is not null and private.has_capability(company_id, 'access.manage'));
create policy roles_update_access_admin on public.roles for update to authenticated
using (company_id is not null and private.has_capability(company_id, 'access.manage'))
with check (company_id is not null and private.has_capability(company_id, 'access.manage'));

drop policy if exists role_permissions_manage_access_admin on public.role_permissions;
create policy role_permissions_insert_access_admin on public.role_permissions for insert to authenticated
with check (exists (select 1 from public.roles r where r.id = role_id
  and r.company_id is not null and private.has_capability(r.company_id, 'access.manage')));
create policy role_permissions_delete_access_admin on public.role_permissions for delete to authenticated
using (exists (select 1 from public.roles r where r.id = role_id
  and r.company_id is not null and private.has_capability(r.company_id, 'access.manage')));

drop policy if exists staff_profiles_manage on public.staff_profiles;
create policy staff_profiles_insert_manage on public.staff_profiles for insert to authenticated
with check (private.has_capability(company_id, 'staff.manage'));
create policy staff_profiles_update_manage on public.staff_profiles for update to authenticated
using (private.has_capability(company_id, 'staff.manage'))
with check (private.has_capability(company_id, 'staff.manage'));

drop policy if exists user_roles_manage_admin on public.user_roles;
create policy user_roles_insert_admin on public.user_roles for insert to authenticated
with check (private.has_capability(company_id, 'access.manage'));
create policy user_roles_update_admin on public.user_roles for update to authenticated
using (private.has_capability(company_id, 'access.manage'))
with check (private.has_capability(company_id, 'access.manage'));
create policy user_roles_delete_admin on public.user_roles for delete to authenticated
using (private.has_capability(company_id, 'access.manage'));

drop policy if exists teams_manage on public.teams;
create policy teams_insert_manage on public.teams for insert to authenticated
with check (private.has_capability(company_id, 'staff.manage'));
create policy teams_update_manage on public.teams for update to authenticated
using (private.has_capability(company_id, 'staff.manage'))
with check (private.has_capability(company_id, 'staff.manage'));

drop policy if exists team_members_manage on public.team_members;
create policy team_members_insert_manage on public.team_members for insert to authenticated
with check (private.has_capability(company_id, 'staff.manage'));
create policy team_members_update_manage on public.team_members for update to authenticated
using (private.has_capability(company_id, 'staff.manage'))
with check (private.has_capability(company_id, 'staff.manage'));
create policy team_members_delete_manage on public.team_members for delete to authenticated
using (private.has_capability(company_id, 'staff.manage'));

drop policy if exists quote_items_write on public.quote_items;
create policy quote_items_insert_draft on public.quote_items for insert to authenticated
with check (exists (select 1 from public.quotes q where q.id = quote_id
  and private.has_capability(q.company_id, 'quotes.create') and q.status = 'Draft'));
create policy quote_items_update_draft on public.quote_items for update to authenticated
using (exists (select 1 from public.quotes q where q.id = quote_id
  and private.has_capability(q.company_id, 'quotes.create') and q.status = 'Draft'))
with check (exists (select 1 from public.quotes q where q.id = quote_id
  and private.has_capability(q.company_id, 'quotes.create') and q.status = 'Draft'));
create policy quote_items_delete_draft on public.quote_items for delete to authenticated
using (exists (select 1 from public.quotes q where q.id = quote_id
  and private.has_capability(q.company_id, 'quotes.create') and q.status = 'Draft'));

drop policy if exists itineraries_write on public.itineraries;
create policy itineraries_insert_manage on public.itineraries for insert to authenticated
with check (private.has_capability(company_id, 'bookings.manage') or private.has_capability(company_id, 'quotes.create'));
create policy itineraries_update_manage on public.itineraries for update to authenticated
using (private.has_capability(company_id, 'bookings.manage') or private.has_capability(company_id, 'quotes.create'))
with check (private.has_capability(company_id, 'bookings.manage') or private.has_capability(company_id, 'quotes.create'));

drop policy if exists suppliers_write on public.suppliers;
create policy suppliers_insert_manage on public.suppliers for insert to authenticated
with check (private.has_capability(company_id, 'suppliers.manage'));
create policy suppliers_update_manage on public.suppliers for update to authenticated
using (private.has_capability(company_id, 'suppliers.manage'))
with check (private.has_capability(company_id, 'suppliers.manage'));

drop policy if exists supplier_contacts_write on public.supplier_contacts;
create policy supplier_contacts_insert_manage on public.supplier_contacts for insert to authenticated
with check (exists (select 1 from public.suppliers s where s.id = supplier_id
  and private.has_capability(s.company_id, 'suppliers.manage')));
create policy supplier_contacts_update_manage on public.supplier_contacts for update to authenticated
using (exists (select 1 from public.suppliers s where s.id = supplier_id
  and private.has_capability(s.company_id, 'suppliers.manage')))
with check (exists (select 1 from public.suppliers s where s.id = supplier_id
  and private.has_capability(s.company_id, 'suppliers.manage')));
create policy supplier_contacts_delete_manage on public.supplier_contacts for delete to authenticated
using (exists (select 1 from public.suppliers s where s.id = supplier_id
  and private.has_capability(s.company_id, 'suppliers.manage')));

drop policy if exists bookings_write on public.bookings;
create policy bookings_insert_manage on public.bookings for insert to authenticated
with check (private.has_capability(company_id, 'bookings.manage'));
create policy bookings_update_manage on public.bookings for update to authenticated
using (private.has_capability(company_id, 'bookings.manage'))
with check (private.has_capability(company_id, 'bookings.manage'));

drop policy if exists booking_services_write on public.booking_services;
create policy booking_services_insert_manage on public.booking_services for insert to authenticated
with check (exists (select 1 from public.bookings b where b.id = booking_id
  and private.has_capability(b.company_id, 'bookings.manage')));
create policy booking_services_update_manage on public.booking_services for update to authenticated
using (exists (select 1 from public.bookings b where b.id = booking_id
  and private.has_capability(b.company_id, 'bookings.manage')))
with check (exists (select 1 from public.bookings b where b.id = booking_id
  and private.has_capability(b.company_id, 'bookings.manage')));
create policy booking_services_delete_manage on public.booking_services for delete to authenticated
using (exists (select 1 from public.bookings b where b.id = booking_id
  and private.has_capability(b.company_id, 'bookings.manage')));

drop policy if exists finance_edit_own_draft on public.financial_transactions;
drop policy if exists finance_approve_separate_user on public.financial_transactions;
create policy finance_update_maker_checker on public.financial_transactions for update to authenticated
using (
  (private.has_capability(company_id, 'finance.prepare') and prepared_by = (select auth.uid()) and status = 'Draft')
  or
  (private.has_capability(company_id, 'finance.approve') and status = 'Pending Approval' and prepared_by <> (select auth.uid()))
)
with check (
  (private.has_capability(company_id, 'finance.prepare') and prepared_by = (select auth.uid())
    and approved_by is null and status in ('Draft','Pending Approval'))
  or
  (private.has_capability(company_id, 'finance.approve') and status = 'Approved'
    and approved_by = (select auth.uid()) and prepared_by <> (select auth.uid()))
);

drop policy if exists exchange_rates_write on public.exchange_rates;
create policy exchange_rates_insert_manage on public.exchange_rates for insert to authenticated
with check (private.has_capability(company_id, 'finance.prepare'));
create policy exchange_rates_update_manage on public.exchange_rates for update to authenticated
using (private.has_capability(company_id, 'finance.prepare'))
with check (private.has_capability(company_id, 'finance.prepare'));

-- Foreign-key indexes used by joins, deletes and policy predicates.
create index if not exists approval_requests_assigned_approver_idx on public.approval_requests(assigned_approver);
create index if not exists approval_requests_company_id_idx on public.approval_requests(company_id);
create index if not exists approval_requests_decided_by_idx on public.approval_requests(decided_by);
create index if not exists approval_requests_requested_by_idx on public.approval_requests(requested_by);
create index if not exists booking_services_booking_id_idx on public.booking_services(booking_id);
create index if not exists booking_services_supplier_id_idx on public.booking_services(supplier_id);
create index if not exists bookings_accepted_quote_id_idx on public.bookings(accepted_quote_id);
create index if not exists bookings_created_by_idx on public.bookings(created_by);
create index if not exists bookings_customer_id_idx on public.bookings(customer_id);
create index if not exists customers_created_by_idx on public.customers(created_by);
create index if not exists documents_booking_id_idx on public.documents(booking_id);
create index if not exists documents_customer_id_idx on public.documents(customer_id);
create index if not exists documents_financial_transaction_id_idx on public.documents(financial_transaction_id);
create index if not exists documents_lead_id_idx on public.documents(lead_id);
create index if not exists documents_quote_id_idx on public.documents(quote_id);
create index if not exists documents_supplier_id_idx on public.documents(supplier_id);
create index if not exists documents_uploaded_by_idx on public.documents(uploaded_by);
create index if not exists financial_transactions_approved_by_idx on public.financial_transactions(approved_by);
create index if not exists financial_transactions_booking_id_idx on public.financial_transactions(booking_id);
create index if not exists financial_transactions_prepared_by_idx on public.financial_transactions(prepared_by);
create index if not exists itineraries_company_id_idx on public.itineraries(company_id);
create index if not exists itineraries_created_by_idx on public.itineraries(created_by);
create index if not exists itineraries_quote_id_idx on public.itineraries(quote_id);
create index if not exists lead_activities_company_id_idx on public.lead_activities(company_id);
create index if not exists lead_activities_lead_id_idx on public.lead_activities(lead_id);
create index if not exists lead_activities_performed_by_idx on public.lead_activities(performed_by);
create index if not exists leads_created_by_idx on public.leads(created_by);
create index if not exists leads_customer_id_idx on public.leads(customer_id);
create index if not exists quote_items_quote_id_idx on public.quote_items(quote_id);
create index if not exists quotes_created_by_idx on public.quotes(created_by);
create index if not exists quotes_customer_id_idx on public.quotes(customer_id);
create index if not exists quotes_lead_id_idx on public.quotes(lead_id);
create index if not exists supplier_contacts_supplier_id_idx on public.supplier_contacts(supplier_id);
create index if not exists suppliers_created_by_idx on public.suppliers(created_by);
create index if not exists tasks_assigned_to_idx on public.tasks(assigned_to);
create index if not exists tasks_created_by_idx on public.tasks(created_by);

commit;
