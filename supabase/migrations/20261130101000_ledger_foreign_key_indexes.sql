create index if not exists journal_entries_company_id_idx on public.journal_entries(company_id);
create index if not exists journal_entries_posted_by_idx on public.journal_entries(posted_by);
create index if not exists journal_lines_account_id_idx on public.journal_lines(account_id);
