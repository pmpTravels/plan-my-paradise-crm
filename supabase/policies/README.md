# Supabase authorization — live implementation

Project: dmxoxyraeiohtkksfypv · PostgreSQL 17 · Sydney.

## Applied and verified
- 16 CRM business tables created in addition to the nine existing company/staff/access tables and the audit table.
- RLS enabled on all 26 public tables.
- Tenant-integrity triggers validate staff, team, lead, quote, booking, finance, itinerary, supplier and document parent relationships.
- Approval requests are tied to a same-company entity and require the appropriate capability; assigned approvers must be active same-company staff.
- Submitted finance amounts/details cannot be changed by the approver; approval records cannot rewrite the original request.
- 77 public RLS policies applied.
- 75 role-to-capability grants seeded across the seven system roles.
- Anonymous table privileges revoked; authenticated users without a valid staff profile/JWT identity see zero lead rows.
- Supabase security advisor returned zero findings after the migrations.
- No overlapping permissive-policy warning remains.
- Cross-company customer/lead integrity was tested with synthetic records inside a rolled-back transaction; mismatched parent company was rejected and same-company parent accepted. The performance advisor currently reports informational unused-index notices because the CRM tables have not yet accumulated real traffic/data.
- Private Storage bucket pmp-private-documents exists with a 25 MiB limit and PDF/JPEG/PNG/WebP allow-list.
- Audit log table and 14 audit triggers are installed; timestamp triggers maintain updated_at on mutable business entities.

## Identity and authorization
The staff identity is staff_profiles.id = auth.uid(). A user must be active, belong to the row's company, and hold the required capability through user_roles → roles → role_permissions → permissions. Lead visibility also checks assignment or manager/team scope.

Authorization helpers live in the non-exposed private schema, use fixed search paths, require the current Auth identity, return boolean decisions, and are not executable by anon/PUBLIC.

## First Managing Director onboarding
The database Auth trigger and deployed bootstrap-md Edge Function are restricted to the exact allow-listed email arvindpratapsinghs138@gmail.com. When that Auth account is created or first signs in, it creates the Managing Director staff profile and role assignment. The function validates the bearer token with Auth before using its server-side service key; that key is never sent to the browser.

The Auth account for the allow-listed email does not yet exist in auth.users, so the invitation has not been sent/accepted. Use the Supabase Auth dashboard's Add user → Invite user flow to create it; the database trigger handles staff profile and role assignment after Auth creates the user. Do not create a password in SQL or ask the user to share credentials.

## Data permissions
- CEO: all current capabilities.
- Managing Director: company operations, leads, customers, quotes, bookings, suppliers and finance preparation/approval/posting, but no access/system administration.
- Manager: team/assignment-scoped business work.
- Sales: assigned leads, customer and quote work.
- Operations: customer service, bookings and suppliers.
- Accounts: finance view/prepare, never self-approve.
- Read-only: limited company view.

RLS policies are separate for read and write actions; UPDATE policies include both USING and WITH CHECK. Child records inherit access from their parent. Deletes are not generally granted to the connected client.

## Private documents
Bucket: pmp-private-documents (private). Object path format: <company-uuid>/<uploader-uuid>/<filename>. Reads require a matching documents metadata row and the caller's RLS access to that row. Uploads require an active staff profile, matching company/uploader path and a relevant capability. Restricted metadata requires documents.view_restricted.

The UI for upload and short-lived signed download links remains to be completed before staff store passports or other identity documents.

## Finance controls and limitations
A database check prevents the preparer and approver from being the same user. RLS separates draft preparation from approval. A trigger prevents approvers from changing submitted transaction details while approving, and approval decisions cannot alter the original request. This is not yet a double-entry ledger; posting/reversal workflows, reconciliations, GST/TCS logic and statutory compliance remain outside the current CRM foundation.

## Tests and release
- supabase/tests/rls_smoke.sql provides read-only checks.
- Verified anon has no SELECT privilege on leads.
- Verified authenticated role with no JWT identity sees zero leads.
- Full tests with each real role, cross-company data, inactive users and maker/checker require the first Auth account and additional test accounts.
- Hosting/deployment is intentionally not performed; main remains untouched.
