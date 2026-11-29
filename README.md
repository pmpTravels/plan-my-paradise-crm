# Plan My Paradise Travels — CRM & Staff Portal

Premium internal workspace for Plan My Paradise Travels.

## Current feature branch build
- Five-sprint workspace navigation and responsive Royal Navy & Champagne Gold interface
- Overview dashboard with lead pipeline, task priorities and recent enquiry snapshot
- Leads, customers, quote calculator, bookings, suppliers, finance tracker, team tasks and destination desk workspaces
- Founder-CEO Academy learning-path framework
- Four-level access and role design (Founder/CEO, Co-Founder/MD, Manager, Staff) with backend-enforcement warnings
- Mobile-friendly preview toolbar with JSON export/restore and print support
- Browser-local demo records with localStorage persistence
- Additive SQL schema draft for Sprints 2–5, reusing the existing company/staff foundation

## Important status
This is an integrated front-end preview, **not a production-connected CRM**. The workspace currently stores demonstration records in the current browser only. It is not connected to Supabase Auth or business tables. Do not enter real customer, passport, payment, or other sensitive information.

The SQL file at `supabase/migrations/202611280001_sprint_2_to_5_schema.sql` is an additive draft and has **not** been applied to the live Supabase project. Existing RLS-enabled company/staff tables are preserved. New business tables must receive company/role/assignment-aware RLS policies and security tests before Data API access is granted.

## Run locally
Open `index.html` in a modern browser. No build tooling is required for this preview.

## Backend and release plan
- Existing Supabase project: PostgreSQL 17, Sydney region
- INR base currency; historical FX snapshots retained on transaction/quote records
- Hosting target: Cloudflare Pages (not deployed)
- Frontend connection: publishable key only; never expose service-role/secret keys
- Individual staff authentication, capability-based permissions, MFA for management/finance
- Private Storage with signed access and explicit document-to-record foreign keys
- `main` remains untouched; development continues on `feature/crm-html-foundation`

## Latest development update
- Refined the HTML preview and added an explicit development-only data warning.
- Added a four-level access design page and browser-local JSON backup/restore actions.
- Added a proposed role-to-capability matrix, RLS implementation design, read-only preflight SQL and release checklist under `docs/` and `supabase/`.
- Inspected the live Supabase foundation: seven system roles and 25 capability codes exist, but role-permission mappings, staff profiles and user-role assignments are empty. Existing RLS remains fail-closed.
- Accounted for Supabase's October 2026 Data API exposure change: new tables must not be assumed exposed by default.
- Added the missing itinerary-to-booking foreign key to the un-applied SQL draft.

## Remaining production gates
1. Confirm invited founder account and trusted staff onboarding; seed the approved role-permission map, then implement/test RLS for every intentionally exposed table.
2. Configure Supabase Auth invitations and staff onboarding.
3. Apply reviewed schema through a versioned migration after policy review; explicitly configure Data API grants only where needed.
4. Connect the frontend to Supabase using environment configuration.
5. Implement immutable quote versions, booking workflows, double-entry accounting and approval separation.
6. Add private document storage, backup/restore tests, automated tests and accessibility checks.
7. Deploy a staging preview, obtain acceptance, then request separate production approval.

## Financial and compliance notes
The preview calculator is an estimate helper, not an accounting ledger. No GST/TCS compliance claim is made. Double-entry posting, reversals, tax treatment and approval thresholds require a separately reviewed implementation and CA input.
