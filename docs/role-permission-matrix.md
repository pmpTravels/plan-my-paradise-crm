# Role-to-permission mapping — applied

Status: seeded in the live Supabase project. Current total: 77 grants across seven roles.

| Capability | CEO | Managing Director | Manager | Sales | Operations | Accounts | Read-only |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| company.view | ✓ | ✓ | — | — | — | — | ✓ |
| company.manage | ✓ | ✓ | — | — | — | — | — |
| staff.view | ✓ | ✓ | ✓ | — | — | — | — |
| staff.manage | ✓ | ✓ | — | — | — | — | — |
| access.manage | ✓ | ✓ | — | — | — | — | — |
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

## Enforcement notes
- Every permission also requires active staff membership in the row's company.
- Sales and managers are assignment/team scoped for leads.
- Accounts can prepare financial transactions but cannot approve their own work.
- Restricted passport/identity documents require CEO-level restricted-document capability; Accounts does not receive this by default.
- The frontend is not the security boundary; all access is enforced by Postgres RLS.
- Managing Director staff/access administration is AAL2-gated by the same restrictive RLS policies as other sensitive staff changes.
- The current app exposes a connected live CRUD workspace, but complete per-role testing still requires real invited accounts.
