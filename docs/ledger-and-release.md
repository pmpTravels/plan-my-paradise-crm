# Finance ledger and release notes

## Double-entry posting
- Chart of accounts is seeded per company with INR base accounts.
- Finance staff prepare a transaction; the preparer submits it for independent approval.
- An independent approver approves/rejects through `approval_requests`.
- Only a different user with `finance.post` can post an approved transaction.
- Posting creates one journal entry and equal debit/credit lines.
- Journal entries and lines reject update/delete; corrections use a reversal entry.
- Duplicate original postings and duplicate reversals are blocked by unique indexes.
- Ledger tables are RLS-enabled, readable only with `finance.view`, and direct client inserts are revoked.
- RPCs exposed in the public API are invoker wrappers around private, permission-checked functions.

## Default account suggestions
| Transaction | Debit | Credit |
|---|---|---|
| Income | 1000 Cash & Bank | 4000 Travel Revenue |
| Expense | 5000 Supplier / Tour Cost | 1000 Cash & Bank |
| Refund | 5200 Refunds & Compensation | 1000 Cash & Bank |
| Commission | 1000 Cash & Bank | 4100 Commission Revenue |

These are defaults only. The accounts team/CA must confirm the correct accounting treatment for each real transaction before posting. GST/TCS compliance is not represented by this ledger.

## Remaining release gates
1. AAL2 is enforced in database policies for finance, approvals, restricted documents and sensitive staff/access writes. MD/CEO/accounts users must enrol TOTP in the connected app's My Profile page.
2. Leaked-password protection is not available on the current Free plan according to current Supabase pricing; this warning remains unless the project plan is upgraded.
3. Complete authenticated browser tests for every role, including cross-company denial and storage access.
4. Test a full quote-to-booking-to-finance workflow with approved dummy records, then verify journal balance and reversal.
5. Run accessibility and mobile-browser checks.
6. Review finance account mappings and GST/TCS treatment with the company's CA.
7. Owner approval is required before Cloudflare Pages staging/production hosting, merging to `main`, or importing real customer data.

## Known limitations
- The connected HTML is a lightweight single-file application, not yet a compiled React/TypeScript application.
- Supabase Auth invitations and MFA settings are not exposed by the connected admin tools; invitations/settings must be completed in Supabase Dashboard.
- No production hosting or main-branch merge has been performed.
