# Plan My Paradise Travels — CRM & Staff Portal

Premium internal CRM for Plan My Paradise Travels.

## Current build
- index.html — original UI prototype with local browser demo data. Do not use it for live customer information.
- connected-crm.html — Supabase-authenticated staff workspace connected to the live CRM database, styled throughout in the approved Alpine Chalet luxury theme (forest green, sage, snow white and champagne accents). Includes live lead/customer CRUD, quote drafts, bookings, suppliers, tasks, day-by-day itineraries, approval requests/decisions, private document upload and signed viewing, staff/team directory, and finance preparation/approval/posting/reversal.
- src/types/database.ts — generated TypeScript database types.
- supabase/migrations/ — versioned business schema, authorization, policy-performance, audit, private-storage, finance immutability and double-entry ledger migrations.
- supabase/functions/bootstrap-md/index.ts — one-time, email-allow-listed Managing Director onboarding function.

## Live backend status
Supabase project: PostgreSQL 17, Sydney region. The following migrations have been applied to the live project:
1. sprint_2_to_5_business_schema — 16 CRM business tables added.
2. crm_authorization_rls_and_founder_onboarding — capability helpers, row-level policies, role grants and first-MD Auth trigger.
3. policy_performance_cleanup — write policies separated from reads and FK indexes added.
4. itinerary_policy_cleanup — final policy overlap removed.
5. audit_and_private_document_storage — audit log, update timestamps and private document bucket.
6. audit_actor_index — audit actor index.
7. tenant_integrity_and_approval_authorization — same-company relationship checks and entity-aware approval policies.
8. finance_approval_immutability — freezes submitted finance details and original approval requests during approval.
9. immutable_double_entry_financial_ledger — company chart of accounts, journal entries/lines, immutable triggers, posting and reversal functions.
10. ledger_rpc_api_and_schema_comments — authenticated public API wrappers for controlled posting/reversal and accurate table documentation.
11. ledger_foreign_key_indexes — indexes for the new journal foreign keys.
12. enforce_aal2_for_sensitive_crm_actions — restrictive AAL2 policies for finance, approvals, restricted documents and sensitive administration.
13. managing_director_staff_access_permissions — grants the Managing Director staff.manage and access.manage; all sensitive writes remain AAL2-gated.

Current verified counts: 29 public tables, all 29 with RLS enabled; 9 seeded chart-of-account rows; 77 role-permission grants; 14 audit triggers; private document bucket created. Ledger tables deny anonymous reads and direct authenticated inserts. Finance, approvals, restricted documents and sensitive administration writes require AAL2. Health advisor reports zero findings; performance advisor reports only unused-index notices on empty tables. Security advisor warns about leaked-password protection, which is not included on the current Free plan.

## Authentication and first account
- Public sign-up remains disabled; access is invitation-only.
- The first Managing Director account is allow-listed for arvindpratapsinghs138@gmail.com.
- When that invited Auth user is created, the database trigger creates the staff profile and assigns the managing_director role. The deployed bootstrap-md Edge Function also handles an Auth account that existed before the trigger was installed.
- The Managing Director Auth account is confirmed and has an active staff profile with the managing_director role and staff/access administration capabilities. Authenticator enrolment/challenge UI has been temporarily removed at the owner's request. Database AAL2 restrictions remain active for finance, approvals, restricted documents and sensitive staff/access changes; those actions remain unavailable until secure MFA is restored. No password is stored in this repository.
- Auth dashboard: https://supabase.com/dashboard/project/dmxoxyraeiohtkksfypv/auth/users
- Supabase project: https://supabase.com/dashboard/project/dmxoxyraeiohtkksfypv

## Security model
- Capability-based authorization through staff_profiles → user_roles → roles → role_permissions → permissions.
- Company membership, active staff status and lead/team assignment are checked in database policies.
- Anonymous table access is revoked. Authenticated users without a staff identity see no CRM rows.
- Finance preparers cannot approve their own transactions.
- Restricted documents require the restricted-document capability; the Storage bucket is private, with upload paths scoped to company and uploader.
- The frontend contains only the Supabase publishable key. Never add service-role or secret keys to the repository.
- No real customer, passport or payment records have been imported. The live tables are empty by design.

## Open the connected app locally
To run locally on desktop: clone the feature branch, run python3 -m http.server 8080 from the repository folder, then open http://localhost:8080/connected-crm.html. A direct file:// open may block remote JavaScript modules.

## Remaining before daily business use
1. Authenticator UI is temporarily disabled; database AAL2 protections remain active. Sensitive finance, approval, restricted-document and staff/access writes are blocked until MFA is restored.
2. Create CEO, operations and accounts test users, then run authenticated role-specific CRUD, cross-company RLS, private Storage and journal posting/reversal tests.
3. Complete accessibility, keyboard-only, mobile-browser and backup restore-drill testing.
4. Have the company's CA approve account mappings and GST/TCS treatment before real financial posting.
5. Production hosting is not configured in this repository connection; the current HTML preview is not a production deployment. Main remains untouched until hosting and runtime release checks are complete.

## Branch and review
Development branch: feature/crm-html-foundation
- Branch: https://github.com/pmpTravels/plan-my-paradise-crm/tree/feature/crm-html-foundation
- Connected CRM source: https://github.com/pmpTravels/plan-my-paradise-crm/blob/feature/crm-html-foundation/connected-crm.html
- Draft PR: https://github.com/pmpTravels/plan-my-paradise-crm/pull/1

## Finance and compliance
Amounts are stored as numeric INR values with original-currency and FX snapshots. Approved transactions can be posted as balanced debit/credit entries through a permission-checked RPC; posted entries are immutable and corrections use reversal entries. No GST/TCS compliance claim is made; tax treatment and statutory reporting require CA review.
