# Supabase authorization implementation notes

Project inspected: `dmxoxyraeiohtkksfypv` (PostgreSQL 17, Sydney). This is a design note; no policies or grants have been applied.

## Verified current state

- Company record exists for Plan My Paradise Travels.
- Existing system roles: `ceo`, `managing_director`, `manager`, `sales`, `operations`, `accounts`, `read_only`.
- Existing permission catalogue contains 25 capability codes.
- `role_permissions` currently has no mappings.
- `staff_profiles` and `user_roles` currently have no rows.
- The nine existing company/staff/access tables have RLS enabled and no policies.
- The 16 business-domain tables in the draft migration have not been created in the live database.
- No new table should be exposed through the Data API until grants and RLS have been deliberately reviewed. Supabase changed the default exposure behavior for new public-schema tables in October 2026; do not assume a newly-created table is automatically reachable.

## Tenant identity model

Use `staff_profiles.id = auth.uid()` as the staff identity because the existing FK already binds it to `auth.users.id`. Validate all of the following for every business request:
1. A matching staff profile exists.
2. Its employment status is `active`.
3. It belongs to the row's `company_id`.
4. The user has the required capability through `user_roles → roles → role_permissions → permissions`.
5. The requested record is within the user's team or assignment scope where the capability is assignment-limited.

Do not infer authorization from editable user metadata. Do not trust a role name or company ID supplied by the browser.

## Policy strategy

- Start with SELECT policies, then add INSERT/UPDATE/DELETE separately by capability.
- UPDATE policies must include both `USING` and `WITH CHECK`.
- Child tables must verify the parent row's company and capability: quote_items → quotes; itinerary_days → itineraries; supplier_contacts → suppliers; booking_services → bookings.
- For lead activities, verify both company and lead assignment visibility.
- For documents, enforce parent-record access plus sensitivity-specific permission. A documents row does not itself authorize Storage object download.
- Finance approval and posting must be separate capabilities. The preparer must never approve their own transaction.
- Keep `anon` denied. Public sign-up remains disabled; only invited users should receive accounts.

## Authorization helper design decision

The existing access tables themselves currently have no RLS policies. A policy that queries them directly can therefore become circular or fail closed. Prefer a narrowly scoped helper in a non-exposed schema only if necessary:
- fixed `search_path`;
- `auth.uid()` required inside the function;
- no caller-controlled SQL or dynamic identifiers;
- only return a boolean capability decision;
- no sensitive row data returned;
- EXECUTE revoked from PUBLIC/anon and granted only to authenticated;
- function owner and SECURITY DEFINER behavior reviewed carefully;
- tests prove cross-company, inactive-staff and unassigned-record denial.

Do not create a broad SECURITY DEFINER helper or put one in the exposed `public` schema. An alternative is to use trusted app_metadata claims populated server-side, but then token refresh and role revocation latency must be explicitly handled. Do not use user_metadata for access decisions.

## Required implementation sequence

1. Confirm invitation accepted and staff identity exists.
2. Create/verify staff profile and company membership using a trusted onboarding path.
3. Seed the role-to-permission map from `docs/role-permission-matrix.md` after management confirms it.
4. Implement the helper or claims model and test it in isolation.
5. Add policies for existing access tables without opening privilege-escalation paths.
6. Add policies for each new business table and child table.
7. Add explicit Data API grants only for tables intentionally exposed to authenticated clients.
8. Add private Storage bucket policies and signed URL flow for documents.
9. Run SQL tests under anon and authenticated identities, every role, inactive users, cross-company users and unassigned records.
10. Run Supabase security and performance advisors. Keep production data inaccessible until all checks pass.

## Release blocker

The current database is intentionally fail-closed. Do not add permissive policies merely to make the HTML preview display data. The front end must wait for secure onboarding, role mappings, policies and tests.
