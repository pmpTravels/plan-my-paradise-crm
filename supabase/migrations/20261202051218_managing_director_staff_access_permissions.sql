-- Allow the Co-Founder & Managing Director to administer staff, teams and role assignments.
-- Sensitive writes remain protected by the existing AAL2 RLS policies.
insert into public.role_permissions (role_id, permission_id)
select r.id, p.id
from public.roles r
join public.permissions p on p.code in ('staff.manage','access.manage')
where r.code='managing_director'
on conflict (role_id, permission_id) do nothing;
