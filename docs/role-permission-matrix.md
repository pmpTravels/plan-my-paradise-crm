# Role-to-permission mapping proposal

Status: proposed seed mapping only. Nothing in this file has been applied to Supabase.

The existing project already contains seven system roles and 25 capability codes. The roles are company-scoped to Plan My Paradise Travels. The current `role_permissions` table contains no mappings, so these roles currently have no capability grants.

## Proposed grants

| Capability | CEO | Managing Director | Manager | Sales | Operations | Accounts | Read-only |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| company.view | ✓ | ✓ | — | — | — | — | ✓ |
| company.manage | ✓ | ✓ | — | — | — | — | — |
| staff.view | ✓ | ✓ | ✓ | — | — | — | — |
| staff.manage | ✓ | — | — | — | — | — | — |
| access.manage | ✓ | — | — | — | — | — | — |
| leads.view_all | ✓ | ✓ | — | — | — | — | — |
| leads.view_assigned | ✓ | ✓ | ✓ | ✓ | — | — | — |
| leads.create | ✓ | ✓ | ✓ | ✓ | — | — | — |
| leads.update_assigned | ✓ | ✓ | ✓ | ✓ | — | — | — |
| customers.view | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| customers.manage | ✓ | ✓ | ✓ | ✓ | — | — | — |
| quotes.view | ✓ | ✓ | ✓ | ✓ | — | — | — |
| quotes.create | ✓ | ✓ | ✓ | ✓ | — | — | — |
| quotes.approve | ✓ | ✓ | — | — | — | — | — |
| bookings.view | ✓ | ✓ | ✓ | — | ✓ | — | — |
| bookings.manage | ✓ | ✓ | ✓ | — | ✓ | — | — |
| suppliers.view | ✓ | ✓ | ✓ | — | ✓ | — | — |
| suppliers.manage | ✓ | ✓ | ✓ | — | ✓ | — | — |
| finance.view | ✓ | ✓ | — | — | — | ✓ | — |
| finance.prepare | ✓ | ✓ | — | — | — | ✓ | — |
| finance.approve | ✓ | ✓ | — | — | — | — | — |
| finance.post | ✓ | ✓ | — | — | — | — | — |
| documents.view_restricted | ✓ | — | — | — | — | — | — |
| reports.view | ✓ | ✓ | ✓ | — | — | ✓ | — |
| system.manage | ✓ | — | — | — | — | — | — |

## Important interpretation

- This table is a starting point for discussion, not a final authorization grant.
- Every checkmark still needs company membership and, where relevant, team/record assignment checks.
- Managers must be restricted to their own permitted department/team; the current permission catalogue does not encode that scope by itself.
- Operations access to customer information must be limited to trip-delivery fields, not all profile data.
- Accounts can prepare transactions but cannot approve their own work. The database constraint and workflow must enforce separation of duties.
- Restricted passport/identity files are not granted to Accounts by default. Access must be explicit, logged and short-lived.
- Read-only is intentionally narrow. It does not imply access to finance, staff personal data, or documents.
- The CEO role receives all currently defined capabilities. New sensitive capabilities should be added deliberately, not automatically.

## Required validation before seeding

1. Confirm the founder/MD role assignment and account identity after the staff Auth invitation is accepted.
2. Confirm whether CEO and MD should both manage company profile settings; this proposal allows both to manage business profile data but only CEO to manage access and system settings.
3. Confirm department manager boundaries and the exact set of fields operations may view.
4. Seed role_permissions only after RLS design, role assignment policy and automated tests are ready.
