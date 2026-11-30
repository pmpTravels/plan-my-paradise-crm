create or replace function private.has_aal2()
returns boolean language sql stable set search_path=''
as $$ select coalesce(auth.jwt()->>'aal','aal1')='aal2'; $$;
revoke all on function private.has_aal2() from public,anon;
grant execute on function private.has_aal2() to authenticated;

drop policy if exists finance_require_aal2 on public.financial_transactions;
create policy finance_require_aal2 on public.financial_transactions as restrictive for all to authenticated using (private.has_aal2()) with check (private.has_aal2());
drop policy if exists approvals_require_aal2 on public.approval_requests;
create policy approvals_require_aal2 on public.approval_requests as restrictive for all to authenticated using (private.has_aal2()) with check (private.has_aal2());
drop policy if exists chart_accounts_require_aal2 on public.chart_of_accounts;
create policy chart_accounts_require_aal2 on public.chart_of_accounts as restrictive for all to authenticated using (private.has_aal2()) with check (private.has_aal2());
drop policy if exists journal_entries_require_aal2 on public.journal_entries;
create policy journal_entries_require_aal2 on public.journal_entries as restrictive for all to authenticated using (private.has_aal2()) with check (private.has_aal2());
drop policy if exists journal_lines_require_aal2 on public.journal_lines;
create policy journal_lines_require_aal2 on public.journal_lines as restrictive for all to authenticated using (private.has_aal2()) with check (private.has_aal2());

drop policy if exists documents_restricted_read_aal2 on public.documents;
create policy documents_restricted_read_aal2 on public.documents as restrictive for select to authenticated using (sensitivity <> 'Restricted' or private.has_aal2());
drop policy if exists documents_restricted_insert_aal2 on public.documents;
create policy documents_restricted_insert_aal2 on public.documents as restrictive for insert to authenticated with check (sensitivity <> 'Restricted' or private.has_aal2());

drop policy if exists staff_profiles_insert_aal2 on public.staff_profiles;
create policy staff_profiles_insert_aal2 on public.staff_profiles as restrictive for insert to authenticated with check (private.has_aal2());
drop policy if exists staff_profiles_update_aal2 on public.staff_profiles;
create policy staff_profiles_update_aal2 on public.staff_profiles as restrictive for update to authenticated using (private.has_aal2()) with check (private.has_aal2());
drop policy if exists teams_insert_aal2 on public.teams;
create policy teams_insert_aal2 on public.teams as restrictive for insert to authenticated with check (private.has_aal2());
drop policy if exists teams_update_aal2 on public.teams;
create policy teams_update_aal2 on public.teams as restrictive for update to authenticated using (private.has_aal2()) with check (private.has_aal2());
drop policy if exists team_members_insert_aal2 on public.team_members;
create policy team_members_insert_aal2 on public.team_members as restrictive for insert to authenticated with check (private.has_aal2());
drop policy if exists team_members_update_aal2 on public.team_members;
create policy team_members_update_aal2 on public.team_members as restrictive for update to authenticated using (private.has_aal2()) with check (private.has_aal2());
drop policy if exists team_members_delete_aal2 on public.team_members;
create policy team_members_delete_aal2 on public.team_members as restrictive for delete to authenticated using (private.has_aal2());
drop policy if exists roles_insert_aal2 on public.roles;
create policy roles_insert_aal2 on public.roles as restrictive for insert to authenticated with check (private.has_aal2());
drop policy if exists roles_update_aal2 on public.roles;
create policy roles_update_aal2 on public.roles as restrictive for update to authenticated using (private.has_aal2()) with check (private.has_aal2());
drop policy if exists user_roles_insert_aal2 on public.user_roles;
create policy user_roles_insert_aal2 on public.user_roles as restrictive for insert to authenticated with check (private.has_aal2());
drop policy if exists user_roles_update_aal2 on public.user_roles;
create policy user_roles_update_aal2 on public.user_roles as restrictive for update to authenticated using (private.has_aal2()) with check (private.has_aal2());
drop policy if exists user_roles_delete_aal2 on public.user_roles;
create policy user_roles_delete_aal2 on public.user_roles as restrictive for delete to authenticated using (private.has_aal2());
drop policy if exists role_permissions_insert_aal2 on public.role_permissions;
create policy role_permissions_insert_aal2 on public.role_permissions as restrictive for insert to authenticated with check (private.has_aal2());
drop policy if exists role_permissions_delete_aal2 on public.role_permissions;
create policy role_permissions_delete_aal2 on public.role_permissions as restrictive for delete to authenticated using (private.has_aal2());

create or replace function private.post_financial_transaction(p_transaction_id uuid,p_debit_account_code text,p_credit_account_code text)
returns uuid language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=auth.uid(); v_tx public.financial_transactions%rowtype; v_debit uuid; v_credit uuid; v_entry uuid; v_amount numeric(18,2);
begin
 if v_uid is null then raise exception 'Authentication required'; end if;
 if not private.has_aal2() then raise exception 'Authenticator MFA (AAL2) is required to post finance'; end if;
 select * into v_tx from public.financial_transactions where id=p_transaction_id for update;
 if not found then raise exception 'Financial transaction not found'; end if;
 if not private.has_capability(v_tx.company_id,'finance.post') then raise exception 'You do not have finance.post permission'; end if;
 if v_tx.status<>'Approved' or v_tx.approved_by is null then raise exception 'Only approved transactions can be posted'; end if;
 if v_tx.prepared_by=v_uid then raise exception 'Preparer cannot post their own transaction'; end if;
 if exists(select 1 from public.journal_entries where financial_transaction_id=p_transaction_id and reversal_of is null) then raise exception 'This transaction has already been posted'; end if;
 v_amount:=round(v_tx.amount_inr,2); if v_amount<=0 then raise exception 'Transaction amount must be greater than zero'; end if;
 select id into v_debit from public.chart_of_accounts where company_id=v_tx.company_id and account_code=p_debit_account_code and is_active;
 select id into v_credit from public.chart_of_accounts where company_id=v_tx.company_id and account_code=p_credit_account_code and is_active;
 if v_debit is null or v_credit is null or v_debit=v_credit then raise exception 'Choose two different active accounts'; end if;
 insert into public.journal_entries(company_id,financial_transaction_id,entry_date,description,posted_by) values(v_tx.company_id,v_tx.id,v_tx.fx_rate_date,v_tx.description,v_uid) returning id into v_entry;
 insert into public.journal_lines(company_id,journal_entry_id,account_id,debit_inr,memo) values(v_tx.company_id,v_entry,v_debit,v_amount,'Debit · '||v_tx.description);
 insert into public.journal_lines(company_id,journal_entry_id,account_id,credit_inr,memo) values(v_tx.company_id,v_entry,v_credit,v_amount,'Credit · '||v_tx.description);
 update public.financial_transactions set status='Posted' where id=v_tx.id;
 return v_entry;
end; $$;

create or replace function private.reverse_journal_entry(p_entry_id uuid,p_reason text)
returns uuid language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=auth.uid(); v_original public.journal_entries%rowtype; v_tx public.financial_transactions%rowtype; v_reversal uuid; v_line record;
begin
 if v_uid is null then raise exception 'Authentication required'; end if;
 if not private.has_aal2() then raise exception 'Authenticator MFA (AAL2) is required to reverse finance'; end if;
 select * into v_original from public.journal_entries where id=p_entry_id;
 if not found then raise exception 'Journal entry not found'; end if;
 if not private.has_capability(v_original.company_id,'finance.post') then raise exception 'You do not have finance.post permission'; end if;
 select * into v_tx from public.financial_transactions where id=v_original.financial_transaction_id for update;
 if exists(select 1 from public.journal_entries where reversal_of=p_entry_id) then raise exception 'This entry has already been reversed'; end if;
 insert into public.journal_entries(company_id,financial_transaction_id,entry_date,description,posted_by,reversal_of)
 values(v_original.company_id,v_original.financial_transaction_id,current_date,'REVERSAL: '||coalesce(nullif(p_reason,''),'Correction')||' · '||v_original.description,v_uid,p_entry_id) returning id into v_reversal;
 for v_line in select * from public.journal_lines where journal_entry_id=p_entry_id loop
  insert into public.journal_lines(company_id,journal_entry_id,account_id,debit_inr,credit_inr,memo)
  values(v_line.company_id,v_reversal,v_line.account_id,v_line.credit_inr,v_line.debit_inr,'Reversal · '||coalesce(p_reason,''));
 end loop;
 update public.financial_transactions set status='Reversed' where id=v_tx.id;
 return v_reversal;
end; $$;
