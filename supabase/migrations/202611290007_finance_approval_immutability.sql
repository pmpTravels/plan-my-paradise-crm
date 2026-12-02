-- Lock financial and approval request payloads once submitted for approval.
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
    if TG_OP='UPDATE' and OLD.status='Pending Approval' and NEW.status='Approved' then
      if (to_jsonb(NEW) - array['status','approved_by','approved_at'])
         is distinct from (to_jsonb(OLD) - array['status','approved_by','approved_at']) then
        raise exception 'Approver may approve a submitted transaction but cannot alter its financial details';
      end if;
    end if;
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
    if TG_OP='UPDATE' and OLD.status='Pending' then
      if (to_jsonb(NEW) - array['status','decided_by','decided_at','decision_note'])
         is distinct from (to_jsonb(OLD) - array['status','decided_by','decided_at','decision_note']) then
        raise exception 'Approval decision cannot alter the original request';
      end if;
    end if;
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

drop policy if exists finance_update_maker_checker on public.financial_transactions;
create policy finance_update_maker_checker on public.financial_transactions for update to authenticated
using (
  (private.has_capability(company_id,'finance.prepare') and prepared_by=(select auth.uid()) and status='Draft')
  or
  (private.has_capability(company_id,'finance.approve') and status='Pending Approval' and prepared_by<>(select auth.uid()))
)
with check (
  (private.has_capability(company_id,'finance.prepare') and prepared_by=(select auth.uid())
    and approved_by is null and status in ('Draft','Pending Approval'))
  or
  (private.has_capability(company_id,'finance.approve') and status='Approved'
    and approved_by=(select auth.uid()) and approved_at is not null
    and prepared_by<>(select auth.uid()))
);

drop policy if exists approvals_decide_other on public.approval_requests;
create policy approvals_decide_other on public.approval_requests for update to authenticated
using (
  status='Pending' and requested_by<>(select auth.uid())
  and (assigned_approver is null or assigned_approver=(select auth.uid()))
  and ((entity_type='Quote' and private.has_capability(company_id,'quotes.approve'))
    or (entity_type in ('Payment','Expense','Refund') and private.has_capability(company_id,'finance.approve'))
    or (entity_type='Booking' and private.has_capability(company_id,'bookings.manage')))
)
with check (
  status in ('Approved','Rejected') and decided_by=(select auth.uid())
  and decided_at is not null and requested_by<>(select auth.uid())
  and (assigned_approver is null or assigned_approver=(select auth.uid()))
  and ((entity_type='Quote' and private.has_capability(company_id,'quotes.approve'))
    or (entity_type in ('Payment','Expense','Refund') and private.has_capability(company_id,'finance.approve'))
    or (entity_type='Booking' and private.has_capability(company_id,'bookings.manage')))
);

commit;
