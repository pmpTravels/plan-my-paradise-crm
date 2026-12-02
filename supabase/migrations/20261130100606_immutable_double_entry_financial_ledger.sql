create table if not exists public.chart_of_accounts (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  account_code text not null,
  account_name text not null,
  account_type text not null check (account_type in ('Asset','Liability','Equity','Income','Expense')),
  normal_balance text not null check (normal_balance in ('Debit','Credit')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(company_id, account_code)
);
create table if not exists public.journal_entries (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  financial_transaction_id uuid not null references public.financial_transactions(id),
  entry_date date not null default current_date,
  description text not null,
  posted_by uuid not null references auth.users(id),
  posted_at timestamptz not null default now(),
  reversal_of uuid references public.journal_entries(id),
  created_at timestamptz not null default now()
);
create unique index if not exists journal_entries_one_original_per_transaction on public.journal_entries(financial_transaction_id) where reversal_of is null;
create unique index if not exists journal_entries_one_reversal_per_entry on public.journal_entries(reversal_of) where reversal_of is not null;
create table if not exists public.journal_lines (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  journal_entry_id uuid not null references public.journal_entries(id),
  account_id uuid not null references public.chart_of_accounts(id),
  debit_inr numeric(18,2) not null default 0 check (debit_inr >= 0),
  credit_inr numeric(18,2) not null default 0 check (credit_inr >= 0),
  memo text,
  created_at timestamptz not null default now(),
  check ((debit_inr > 0 and credit_inr = 0) or (credit_inr > 0 and debit_inr = 0))
);
create index if not exists journal_lines_entry_idx on public.journal_lines(journal_entry_id);
create index if not exists journal_lines_account_idx on public.journal_lines(company_id, account_id);
alter table public.chart_of_accounts enable row level security;
alter table public.journal_entries enable row level security;
alter table public.journal_lines enable row level security;
drop policy if exists chart_of_accounts_read_finance on public.chart_of_accounts;
create policy chart_of_accounts_read_finance on public.chart_of_accounts for select to authenticated using (private.has_capability(company_id,'finance.view'));
drop policy if exists journal_entries_read_finance on public.journal_entries;
create policy journal_entries_read_finance on public.journal_entries for select to authenticated using (private.has_capability(company_id,'finance.view'));
drop policy if exists journal_lines_read_finance on public.journal_lines;
create policy journal_lines_read_finance on public.journal_lines for select to authenticated using (private.has_capability(company_id,'finance.view'));
revoke all on public.chart_of_accounts, public.journal_entries, public.journal_lines from anon, authenticated;
grant select on public.chart_of_accounts, public.journal_entries, public.journal_lines to authenticated;
create or replace function private.prevent_ledger_mutation() returns trigger language plpgsql set search_path='' as $$ begin raise exception 'Posted ledger records are immutable. Create a reversal entry instead.'; end; $$;
drop trigger if exists journal_entries_immutable on public.journal_entries;
create trigger journal_entries_immutable before update or delete on public.journal_entries for each row execute function private.prevent_ledger_mutation();
drop trigger if exists journal_lines_immutable on public.journal_lines;
create trigger journal_lines_immutable before update or delete on public.journal_lines for each row execute function private.prevent_ledger_mutation();
create or replace function private.post_financial_transaction(p_transaction_id uuid,p_debit_account_code text,p_credit_account_code text) returns uuid
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=auth.uid(); v_tx public.financial_transactions%rowtype; v_debit uuid; v_credit uuid; v_entry uuid; v_amount numeric(18,2);
begin
 if v_uid is null then raise exception 'Authentication required'; end if;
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
create or replace function private.reverse_journal_entry(p_entry_id uuid,p_reason text) returns uuid
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=auth.uid(); v_original public.journal_entries%rowtype; v_tx public.financial_transactions%rowtype; v_reversal uuid; v_line record;
begin
 if v_uid is null then raise exception 'Authentication required'; end if;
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
revoke all on function private.post_financial_transaction(uuid,text,text) from public,anon;
revoke all on function private.reverse_journal_entry(uuid,text) from public,anon;
grant execute on function private.post_financial_transaction(uuid,text,text) to authenticated;
grant execute on function private.reverse_journal_entry(uuid,text) to authenticated;
insert into public.chart_of_accounts(company_id,account_code,account_name,account_type,normal_balance)
select c.id,a.account_code,a.account_name,a.account_type,a.normal_balance from public.companies c cross join (values
 ('1000','Cash & Bank','Asset','Debit'),('1100','Accounts Receivable','Asset','Debit'),('2000','Supplier Payables','Liability','Credit'),
 ('2100','Customer Advances','Liability','Credit'),('4000','Travel Revenue','Income','Credit'),('4100','Commission Revenue','Income','Credit'),
 ('5000','Supplier / Tour Cost','Expense','Debit'),('5100','Operating Expense','Expense','Debit'),('5200','Refunds & Compensation','Expense','Debit')
) as a(account_code,account_name,account_type,normal_balance) on conflict(company_id,account_code) do nothing;
