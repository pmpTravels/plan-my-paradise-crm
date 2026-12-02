# CRM Implementation & Release Checklist

## UI foundation
- [x] Responsive five-sprint navigation and dashboard prototype
- [x] Lead, customer, quote, booking, supplier, finance, task, itinerary, approval, document and team workspaces
- [x] Four-level access design page
- [x] Browser-local JSON export/restore in prototype
- [x] Connected Supabase Auth workspace created in connected-crm.html
- [x] Live lead/customer entry and lead pipeline-stage update UI
- [x] Live quote, booking, supplier, finance-preparation and task entry forms
- [ ] Keyboard-only navigation and focus review
- [ ] Screen-reader labels and contrast review
- [ ] Test on Android Chrome, iOS Safari and desktop browsers

## Data and authorization
- [x] Additive Sprint 2–5 schema applied to live Supabase
- [x] Itinerary-to-booking foreign key and integrity checks
- [x] Inspect existing company/staff/role/team schema and seeded role records
- [x] Seven system roles and 25 capability codes verified
- [x] 77 role-permission grants verified (including Managing Director staff/access administration)
- [x] Company-membership and assignment-aware RLS applied to all public tables
- [x] All 29 public tables have RLS enabled
- [x] Anonymous table privileges revoked
- [x] Finance maker/checker database constraint and separate approval policy
- [x] Private document bucket and storage object policies created
- [x] Audit log table and 14 audit triggers installed
- [x] updated_at triggers and FK indexes installed
- [ ] Supabase security advisor: leaked-password protection warning remains
- [x] Policy overlap warning removed
- [x] Read-only RLS smoke test file added
- [x] Same-company relationship triggers and approval target checks installed
- [x] Submitted financial transaction payloads locked during approval
- [ ] Test all role paths with real Auth sessions and cross-company fixtures (MD account exists; additional role accounts and live browser test still required)
- [x] Add private document upload UI with file-type/size validation, metadata linkage and short-lived signed download URLs
- [x] Add company-scoped chart of accounts and immutable double-entry journal
- [x] Add controlled posting RPC for approved transactions (balanced debit/credit)
- [x] Add immutable reversal journal workflow and duplicate-post/reversal guards

## Authentication
- [x] Public sign-up remains disabled; invited users only
- [x] One-time allow-listed Managing Director onboarding trigger installed
- [x] bootstrap-md Edge Function deployed with JWT verification
- [x] Connected frontend uses publishable key only
- [x] Managing Director Auth account confirmed; active staff profile and managing_director role verified in Supabase
- [x] Enforce AAL2 for finance, approvals, restricted documents and sensitive staff/access writes through restrictive RLS policies
- [x] TOTP enrollment/login challenge UI temporarily removed at owner's request; database AAL2 restrictions remain enabled
- [ ] Restore authenticator UI before enabling sensitive finance, approval, restricted-document and staff/access actions; database AAL2 remains enforced
- [x] Add staff directory and team creation UI
- [x] Grant Managing Director staff.manage and access.manage; sensitive writes remain AAL2-gated
- [ ] Send staff invitations through Supabase Auth (Auth admin action unavailable in connected tools; administrator action required)

## Integration
- [x] Supabase client integration in connected-crm.html
- [x] Apply Alpine Chalet theme to sign-in, navigation, dashboard, cards, forms, tables, buttons and responsive layouts
- [x] Preserve the existing Supabase authentication and CRUD JavaScript while updating visual presentation
- [x] Generated database TypeScript types committed
- [x] Live CRUD integration for leads, customers, quotes, bookings, suppliers, finance preparation and tasks
- [x] Add missing create buttons to Quote Studio, Bookings, Suppliers and Team Tasks
- [x] Add itinerary creation and day editor
- [x] Add approval request and decision queue UI
- [x] Add team directory and team creation UI
- [x] Add document upload and secure-view UI
- [x] Add manual backup/restore runbook for Free plan; automatic backups and quarterly restore drill remain operational tasks

## Release
- [x] Versioned migrations applied and migration history verified
- [x] Security and health advisors rerun after ledger migrations
- [ ] Leaked-password protection is not available on the current Free plan; Security Advisor warning remains unless the plan is upgraded
- [ ] End-to-end tests with staff accounts (MD Auth profile exists; CEO and staff test accounts still required)
- [ ] Accessibility and mobile-browser testing (requires real browser/device pass)
- [ ] Configure production hosting/domain (no hosting provider is currently connected; HTML preview is not production)
- [ ] Complete authenticated runtime, accessibility, mobile and restore-drill tests before production release
- [ ] Keep main branch untouched until review/approval
