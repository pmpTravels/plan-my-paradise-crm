create or replace function public.post_financial_transaction(p_transaction_id uuid,p_debit_account_code text,p_credit_account_code text) returns uuid
language sql security invoker set search_path='' as $$ select private.post_financial_transaction(p_transaction_id,p_debit_account_code,p_credit_account_code); $$;
create or replace function public.reverse_journal_entry(p_entry_id uuid,p_reason text) returns uuid
language sql security invoker set search_path='' as $$ select private.reverse_journal_entry(p_entry_id,p_reason); $$;
grant usage on schema private to authenticated;
revoke all on function public.post_financial_transaction(uuid,text,text) from public,anon;
revoke all on function public.reverse_journal_entry(uuid,text) from public,anon;
grant execute on function public.post_financial_transaction(uuid,text,text) to authenticated;
grant execute on function public.reverse_journal_entry(uuid,text) to authenticated;
comment on table public.financial_transactions is 'Finance preparation and approval records. Approved records are posted to the immutable double-entry journal through the controlled posting function.';
comment on table public.documents is 'Private document metadata. Files are stored in the pmp-private-documents bucket and accessed with short-lived signed URLs.';
