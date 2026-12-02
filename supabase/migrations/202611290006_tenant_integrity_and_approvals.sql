-- Enforce tenant consistency across all cross-table relationships.
begin;

create or replace function private.enforce_company_relations()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog
as $tenant$
declare
  v jsonb := to_jsonb(new);
  v_company uuid := nullif(v->>'company_id','')::uuid;
  v_parent_company uuid;
  v_id uuid;
begin
  if TG_TABLE_NAME = 'staff_profiles' then
    v_id := nullif(v->>'manager_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.staff_profiles where id=v_id and employment_status='active';
      if v_parent_company is distinct from v_company then raise exception 'Staff manager must be active staff in the same company'; end if;
    end if;
    v_id := nullif(v->>'branch_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.branches where id=v_id;
      if v_parent_company is distinct from v_company then raise exception 'Staff branch must belong to the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'user_roles' then
    select company_id into v_parent_company from public.staff_profiles where id=(v->>'user_id')::uuid and employment_status='active';
    if v_parent_company is distinct from v_company then raise exception 'Role recipient must be active staff in the same company'; end if;
    if not exists (select 1 from public.roles r where r.id=(v->>'role_id')::uuid
      and (r.company_id=v_company or r.company_id is null)) then
      raise exception 'Assigned role must be global or belong to the same company';
    end if;
    v_id := nullif(v->>'assigned_by','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.staff_profiles where id=v_id and employment_status='active';
      if v_parent_company is distinct from v_company then raise exception 'Role assigner must be active staff in the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'teams' then
    v_id := nullif(v->>'manager_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.staff_profiles where id=v_id and employment_status='active';
      if v_parent_company is distinct from v_company then raise exception 'Team manager must be active staff in the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'team_members' then
    select company_id into v_parent_company from public.teams where id=(v->>'team_id')::uuid and is_active;
    if v_parent_company is distinct from v_company then raise exception 'Team must belong to the same company'; end if;
    select company_id into v_parent_company from public.staff_profiles where id=(v->>'user_id')::uuid and employment_status='active';
    if v_parent_company is distinct from v_company then raise exception 'Team member must be active staff in the same company'; end if;
    v_id := nullif(v->>'added_by','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.staff_profiles where id=v_id and employment_status='active';
      if v_parent_company is distinct from v_company then raise exception 'Team assigner must be active staff in the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'tasks' then
    v_id := nullif(v->>'assigned_to','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.staff_profiles where id=v_id and employment_status='active';
      if v_parent_company is distinct from v_company then raise exception 'Task assignee must be active staff in the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'leads' then
    v_id := nullif(v->>'customer_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.customers where id=v_id;
      if v_parent_company is distinct from v_company then raise exception 'Lead customer must belong to the same company'; end if;
    end if;
    v_id := nullif(v->>'assigned_to','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.staff_profiles where id=v_id and employment_status='active';
      if v_parent_company is distinct from v_company then raise exception 'Lead assignee must be active staff in the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'quotes' then
    v_id := nullif(v->>'lead_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.leads where id=v_id;
      if v_parent_company is distinct from v_company then raise exception 'Quote lead must belong to the same company'; end if;
    end if;
    v_id := nullif(v->>'customer_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.customers where id=v_id;
      if v_parent_company is distinct from v_company then raise exception 'Quote customer must belong to the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'bookings' then
    v_id := nullif(v->>'customer_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.customers where id=v_id;
      if v_parent_company is distinct from v_company then raise exception 'Booking customer must belong to the same company'; end if;
    end if;
    v_id := nullif(v->>'accepted_quote_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.quotes where id=v_id;
      if v_parent_company is distinct from v_company then raise exception 'Accepted quote must belong to the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'financial_transactions' then
    v_id := nullif(v->>'booking_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.bookings where id=v_id;
      if v_parent_company is distinct from v_company then raise exception 'Financial transaction booking must belong to the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'itineraries' then
    v_id := nullif(v->>'quote_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.quotes where id=v_id;
      if v_parent_company is distinct from v_company then raise exception 'Itinerary quote must belong to the same company'; end if;
    end if;
    v_id := nullif(v->>'booking_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.bookings where id=v_id;
      if v_parent_company is distinct from v_company then raise exception 'Itinerary booking must belong to the same company'; end if;
    end if;
  elsif TG_TABLE_NAME = 'booking_services' then
    v_id := nullif(v->>'supplier_id','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.suppliers where id=v_id;
      select b.company_id into v_parent_company from public.bookings b where b.id=(v->>'booking_id')::uuid;
      if not exists (select 1 from public.suppliers s where s.id=v_id and s.company_id=v_parent_company) then
        raise exception 'Booking service supplier must belong to the booking company';
      end if;
    end if;
  elsif TG_TABLE_NAME = 'documents' then
    v_id := nullif(v->>'customer_id','')::uuid;
    if v_id is not null then select company_id into v_parent_company from public.customers where id=v_id; end if;
    if v_id is null then v_id := nullif(v->>'lead_id','')::uuid; if v_id is not null then select company_id into v_parent_company from public.leads where id=v_id; end if; end if;
    if v_id is null then v_id := nullif(v->>'quote_id','')::uuid; if v_id is not null then select company_id into v_parent_company from public.quotes where id=v_id; end if; end if;
    if v_id is null then v_id := nullif(v->>'booking_id','')::uuid; if v_id is not null then select company_id into v_parent_company from public.bookings where id=v_id; end if; end if;
    if v_id is null then v_id := nullif(v->>'supplier_id','')::uuid; if v_id is not null then select company_id into v_parent_company from public.suppliers where id=v_id; end if; end if;
    if v_id is null then v_id := nullif(v->>'financial_transaction_id','')::uuid; if v_id is not null then select company_id into v_parent_company from public.financial_transactions where id=v_id; end if; end if;
    if v_parent_company is distinct from v_company then raise exception 'Document parent must belong to the same company'; end if;
  elsif TG_TABLE_NAME = 'approval_requests' then
    if v->>'entity_type' = 'Quote' then
      select company_id into v_parent_company from public.quotes where id=(v->>'entity_id')::uuid;
    elsif v->>'entity_type' = 'Booking' then
      select company_id into v_parent_company from public.bookings where id=(v->>'entity_id')::uuid;
    else
      select company_id into v_parent_company from public.financial_transactions where id=(v->>'entity_id')::uuid;
    end if;
    if v_parent_company is distinct from v_company then raise exception 'Approval target must belong to the same company'; end if;
    v_id := nullif(v->>'assigned_approver','')::uuid;
    if v_id is not null then
      select company_id into v_parent_company from public.staff_profiles where id=v_id and employment_status='active';
      if v_parent_company is distinct from v_company then raise exception 'Approver must be active staff in the same company'; end if;
    end if;
  end if;
  return new;
end;
$tenant$;

revoke all on function private.enforce_company_relations() from public, anon, authenticated;

drop trigger if exists staff_profiles_company_integrity on public.staff_profiles;
create trigger staff_profiles_company_integrity before insert or update on public.staff_profiles for each row execute function private.enforce_company_relations();
drop trigger if exists user_roles_company_integrity on public.user_roles;
create trigger user_roles_company_integrity before insert or update on public.user_roles for each row execute function private.enforce_company_relations();
drop trigger if exists teams_company_integrity on public.teams;
create trigger teams_company_integrity before insert or update on public.teams for each row execute function private.enforce_company_relations();
drop trigger if exists team_members_company_integrity on public.team_members;
create trigger team_members_company_integrity before insert or update on public.team_members for each row execute function private.enforce_company_relations();
drop trigger if exists tasks_company_integrity on public.tasks;
create trigger tasks_company_integrity before insert or update on public.tasks for each row execute function private.enforce_company_relations();

drop trigger if exists leads_company_integrity on public.leads;
create trigger leads_company_integrity before insert or update on public.leads for each row execute function private.enforce_company_relations();
drop trigger if exists quotes_company_integrity on public.quotes;
create trigger quotes_company_integrity before insert or update on public.quotes for each row execute function private.enforce_company_relations();
drop trigger if exists bookings_company_integrity on public.bookings;
create trigger bookings_company_integrity before insert or update on public.bookings for each row execute function private.enforce_company_relations();
drop trigger if exists finance_company_integrity on public.financial_transactions;
create trigger finance_company_integrity before insert or update on public.financial_transactions for each row execute function private.enforce_company_relations();
drop trigger if exists itineraries_company_integrity on public.itineraries;
create trigger itineraries_company_integrity before insert or update on public.itineraries for each row execute function private.enforce_company_relations();
drop trigger if exists booking_services_company_integrity on public.booking_services;
create trigger booking_services_company_integrity before insert or update on public.booking_services for each row execute function private.enforce_company_relations();
drop trigger if exists documents_company_integrity on public.documents;
create trigger documents_company_integrity before insert or update on public.documents for each row execute function private.enforce_company_relations();
drop trigger if exists approval_requests_company_integrity on public.approval_requests;
create trigger approval_requests_company_integrity before insert or update on public.approval_requests for each row execute function private.enforce_company_relations();

-- A request must be made by a staff member with authority over its target entity.
drop policy if exists approvals_insert_self on public.approval_requests;
create policy approvals_insert_self on public.approval_requests for insert to authenticated
with check (
  requested_by = (select auth.uid()) and status = 'Pending' and decided_by is null
  and (
    (entity_type='Quote' and private.has_capability(company_id,'quotes.create')
      and exists (select 1 from public.quotes q where q.id=entity_id and q.company_id=approval_requests.company_id))
    or
    (entity_type='Booking' and private.has_capability(company_id,'bookings.manage')
      and exists (select 1 from public.bookings b where b.id=entity_id and b.company_id=approval_requests.company_id))
    or
    (entity_type in ('Payment','Expense','Refund') and private.has_capability(company_id,'finance.prepare')
      and exists (select 1 from public.financial_transactions f where f.id=entity_id and f.company_id=approval_requests.company_id))
  )
);

drop policy if exists approvals_decide_other on public.approval_requests;
create policy approvals_decide_other on public.approval_requests for update to authenticated
using (
  status='Pending' and requested_by <> (select auth.uid())
  and (assigned_approver is null or assigned_approver=(select auth.uid()))
  and ((entity_type='Quote' and private.has_capability(company_id,'quotes.approve'))
    or (entity_type in ('Payment','Expense','Refund') and private.has_capability(company_id,'finance.approve'))
    or (entity_type='Booking' and private.has_capability(company_id,'bookings.manage')))
)
with check (
  status in ('Approved','Rejected') and decided_by=(select auth.uid())
  and requested_by <> (select auth.uid())
  and ((entity_type='Quote' and private.has_capability(company_id,'quotes.approve'))
    or (entity_type in ('Payment','Expense','Refund') and private.has_capability(company_id,'finance.approve'))
    or (entity_type='Booking' and private.has_capability(company_id,'bookings.manage')))
);

-- Re-check document parent company for each entity type on reads.
drop policy if exists documents_read_scoped on public.documents;
create policy documents_read_scoped on public.documents for select to authenticated
using (
  (sensitivity='Restricted' and private.has_capability(company_id,'documents.view_restricted'))
  or
  (sensitivity<>'Restricted' and (
    (customer_id is not null and exists (select 1 from public.customers c where c.id=customer_id
      and c.company_id=documents.company_id and private.has_capability(c.company_id,'customers.view')))
    or (lead_id is not null and exists (select 1 from public.leads l where l.id=lead_id
      and l.company_id=documents.company_id and private.can_access_lead(l.company_id,l.assigned_to)))
    or (quote_id is not null and exists (select 1 from public.quotes q where q.id=quote_id
      and q.company_id=documents.company_id and private.has_capability(q.company_id,'quotes.view')))
    or (booking_id is not null and exists (select 1 from public.bookings b where b.id=booking_id
      and b.company_id=documents.company_id and private.has_capability(b.company_id,'bookings.view')))
    or (supplier_id is not null and exists (select 1 from public.suppliers s where s.id=supplier_id
      and s.company_id=documents.company_id and private.has_capability(s.company_id,'suppliers.view')))
    or (financial_transaction_id is not null and exists (select 1 from public.financial_transactions f where f.id=financial_transaction_id
      and f.company_id=documents.company_id and private.has_capability(f.company_id,'finance.view')))
  ))
);

commit;
