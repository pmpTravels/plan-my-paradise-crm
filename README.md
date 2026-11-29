# Plan My Paradise Travels — CRM & Staff Portal

Premium internal CRM for Plan My Paradise Travels.

## Current build
- index.html — original UI prototype with local browser demo data. Do not use it for live customer information.
- connected-crm.html — Supabase-authenticated staff workspace connected to the live CRM database, styled throughout in the approved Alpine Chalet luxury theme (forest green, sage, snow white and champagne accents). Includes live lead and customer entry, pipeline-stage updates, quote drafts, bookings, supplier records, finance preparation and tasks.
- src/types/database.ts — generated TypeScript database types.
- supabase/migrations/ — versioned business schema, authorization, policy-performance, audit, private-storage and index migrations.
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

Current verified counts: 26 public tables, all 26 with RLS enabled; 77 public RLS policies; 75 role-permission grants; 14 audit triggers; private document bucket created. Supabase security advisor currently reports zero security findings. Performance advisor has informational unused-index notices because the new tables are not yet populated; no multiple-permissive-policy warning remains.

## Authentication and first account
- Public sign-up remains disabled; access is invitation-only.
- The first Managing Director account is allow-listed for arvindpratapsinghs138@gmail.com.
- When that invited Auth user is created, the database trigger creates the staff profile and assigns the managing_director role. The deployed bootstrap-md Edge Function also handles an Auth account that existed before the trigger was installed.
- The user must still accept the Supabase invitation and set their password. No password is stored in this repository.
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
1. Send/accept the first Auth invitation and verify the Managing Director profile is created.
2. Sign in to connected-crm.html and run role-specific live CRUD checks with real authenticated sessions.
3. Complete MFA enforcement for management and finance accounts.
4. Add the remaining document upload UI, itinerary editor, approval queue and staff/team administration UI.
5. Complete accessibility, mobile-browser and backup/restore testing.
6. Finance remains a controlled transaction-preparation workflow, not a double-entry accounting ledger or tax-compliance system.
7. Hosting/deployment is intentionally not performed in this task. main is untouched and the draft PR is not merged.

## Branch and review
Development branch: feature/crm-html-foundation
- Branch: https://github.com/pmpTravels/plan-my-paradise-crm/tree/feature/crm-html-foundation
- Connected CRM source: https://github.com/pmpTravels/plan-my-paradise-crm/blob/feature/crm-html-foundation/connected-crm.html
- Draft PR: https://github.com/pmpTravels/plan-my-paradise-crm/pull/1

## Finance and compliance
Amounts are stored as numeric INR values with original-currency and FX snapshots. The current finance module is not a double-entry ledger. No GST/TCS compliance claim is made; tax treatment and statutory reporting require CA review.
