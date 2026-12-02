# Plan My Paradise CRM — Proposed Access Matrix

Status: design specification only. This file does not grant access or create database policies.

## Four authority levels

| Level | Role | Scope |
|---|---|---|
| 1 | CEO & Founder | Company-wide governance, security configuration, role administration, final escalations and full reporting |
| 2 | Co-Founder & Managing Director | Company-wide day-to-day management, sales, operations, supplier and booking oversight; restricted from changing the CEO identity or protected security settings |
| 3 | Department Manager | Records belonging to permitted teams; team assignments, follow-ups, task oversight and operational approvals within delegated limits |
| 4 | Staff | Own or explicitly assigned records, limited by job function and capability |

## Staff capabilities by function

- Sales: assigned leads and customers, quote preparation, follow-up activity; no unrestricted finance or passport-document access.
- Operations: assigned bookings, itinerary delivery, supplier confirmations and operational tasks; only the minimum traveller details required to deliver a trip.
- Accounts: permitted invoices, receipts, financial transactions and reconciliation; no automatic access to passport scans or unrelated customer documents.
- Read-only access: explicit module and record allowlist; no export or document download unless separately granted.

## Non-negotiable controls

1. Every staff member has an individual Auth identity. No shared accounts.
2. Every tenant-owned row is scoped by the user's active company membership.
3. Team and assignment access is checked server-side, not by hiding UI controls.
4. UPDATE policies require both a valid USING predicate and a WITH CHECK predicate.
5. Financial preparer cannot approve their own payment, expense or refund request.
6. Approval thresholds and permitted approver roles are data-driven and auditable.
7. Passport/identity documents use private Storage buckets and short-lived signed URLs; metadata visibility alone does not grant file access.
8. Financial records are not silently deleted or overwritten; corrections use linked reversals/adjustments.
9. Service-role credentials never appear in browser code, HTML, build output or client logs.
10. RLS tests cover anonymous, unauthenticated, each role, cross-company access, unassigned records and sensitive documents.

## Table relationship policy notes

- Direct company-owned tables: customers, leads, lead_activities, quotes, itineraries, suppliers, bookings, financial_transactions, tasks, approval_requests, exchange_rates and documents.
- Child rows inherit scope through their parent: quote_items → quotes; itinerary_days → itineraries; supplier_contacts → suppliers; booking_services → bookings.
- A policy on a child table must verify the parent belongs to the caller's active company and that the caller has the required capability.
- Documents require both company membership and entity-specific access; restricted documents require an additional permission check.

## Existing-schema verification required before writing policies

Inspect the exact definitions and seed data for companies, staff_profiles, roles, permissions, user_roles, teams and team_members. Do not assume a role code, membership column, or team relation. Policies must use the actual schema and reject ambiguous or missing memberships by default.

## Release gates

No production schema application, public Data API grant, auth-user creation, live customer import or production deployment is authorised by this design document. Complete policy implementation, SQL tests, advisor review, backup/restore tests and staging acceptance first.
