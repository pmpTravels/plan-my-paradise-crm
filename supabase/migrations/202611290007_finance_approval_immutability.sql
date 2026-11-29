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
  if TG_TABLE_NAME = 'financial_transactions' then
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
  else
    return new;
  end if;
  return new;
end;
$tenant$;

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
