# CRM Implementation & Release Checklist

## UI foundation
- [x] Responsive five-sprint navigation and dashboard
- [x] Lead, customer, quote, booking, supplier, finance, task and destination workspaces
- [x] Four-level access design page
- [x] Browser-local JSON export and restore
- [x] Explicit sample-data and non-production warning
- [ ] Keyboard-only navigation and focus review
- [ ] Screen-reader labels and contrast review
- [ ] Test on Android Chrome, iOS Safari and desktop browsers

## Data and authorization
- [x] Additive Sprint 2–5 schema draft
- [x] Itinerary-to-booking foreign key added to draft
- [x] Inspect existing company/staff/role/team schema and seeded role records
- [x] Confirm seven role records and 25 capability codes exist
- [x] Confirm role-permission mappings and staff assignments are currently empty
- [x] Add RLS design and read-only preflight SQL
- [ ] Confirm founder Auth invitation and create staff profile via trusted onboarding
- [ ] Seed the approved role-permission mapping
- [ ] Implement company-membership and assignment-aware RLS for all 16 new tables
- [ ] Explicitly decide Data API exposure/grants for each new table
- [ ] Test every SELECT/INSERT/UPDATE/DELETE path for each capability
- [ ] Add cross-company and unauthenticated denial tests
- [ ] Decide private Storage buckets, metadata policies and signed URL expiry
- [ ] Add audit log and immutable financial posting/reversal model
- [ ] Add updated_at triggers and operational indexes after query review

## Integration
- [ ] Complete staff invitation and onboarding flow through Supabase Auth
- [ ] Connect client using only the publishable key and RLS
- [ ] Add environment-based configuration; no secrets in source
- [ ] Replace browser-local state with database-backed queries and mutations
- [ ] Add quote versioning, PDF generation and approval workflows
- [ ] Add backup, restore and data-retention procedures

## Release
- [ ] Run SQL validation and Supabase security/performance advisors
- [ ] Test staging with synthetic data and role-specific accounts
- [ ] Verify mobile layout and core user journeys
- [ ] Confirm Cloudflare Pages configuration and preview URL
- [ ] Obtain explicit production-release approval before deploying
