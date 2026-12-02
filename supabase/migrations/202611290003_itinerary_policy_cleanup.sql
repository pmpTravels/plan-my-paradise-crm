begin;
drop policy if exists itinerary_days_write on public.itinerary_days;
create policy itinerary_days_insert_manage on public.itinerary_days for insert to authenticated
with check (exists (select 1 from public.itineraries i where i.id = itinerary_id
  and (private.has_capability(i.company_id, 'bookings.manage') or private.has_capability(i.company_id, 'quotes.create'))));
create policy itinerary_days_update_manage on public.itinerary_days for update to authenticated
using (exists (select 1 from public.itineraries i where i.id = itinerary_id
  and (private.has_capability(i.company_id, 'bookings.manage') or private.has_capability(i.company_id, 'quotes.create'))))
with check (exists (select 1 from public.itineraries i where i.id = itinerary_id
  and (private.has_capability(i.company_id, 'bookings.manage') or private.has_capability(i.company_id, 'quotes.create'))));
create policy itinerary_days_delete_manage on public.itinerary_days for delete to authenticated
using (exists (select 1 from public.itineraries i where i.id = itinerary_id
  and (private.has_capability(i.company_id, 'bookings.manage') or private.has_capability(i.company_id, 'quotes.create'))));
commit;