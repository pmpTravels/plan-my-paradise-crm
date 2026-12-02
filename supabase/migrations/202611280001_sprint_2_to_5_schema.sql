-- Plan My Paradise CRM: additive business-domain schema for Sprints 2–5
-- Review and apply only after access policies and role mapping are approved.
-- Existing Sprint 1 company/staff tables are intentionally reused, not recreated.
begin;

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  full_name text not null,
  phone text,
  email text,
  city text,
  country text not null default 'India',
  preferences jsonb not null default '{}'::jsonb,
  notes text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  customer_id uuid references public.customers(id),
  customer_name text not null,
  phone text,
  email text,
  destination text not null,
  travel_start date,
  travel_end date,
  travellers integer not null default 1 check (travellers > 0),
  trip_type text,
  budget_amount numeric(18,2),
  budget_currency char(3) not null default 'INR',
  stage text not null default 'New' check (stage in ('New','Contacted','Quotation sent','Follow-up','Confirmed','Lost')),
  source text,
  assigned_to uuid references public.staff_profiles(id),
  created_by uuid references auth.users(id),
  next_follow_up_at timestamptz,
  lost_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.lead_activities (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  lead_id uuid not null references public.leads(id) on delete cascade,
  activity_type text not null,
  summary text not null,
  body text,
  performed_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.quotes (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  lead_id uuid references public.leads(id),
  customer_id uuid references public.customers(id),
  quote_number text not null,
  version integer not null default 1 check (version > 0),
  status text not null default 'Draft' check (status in ('Draft','Internal review','Sent','Accepted','Rejected','Expired')),
  currency char(3) not null default 'INR',
  supplier_cost numeric(18,2) not null default 0,
  fx_to_inr numeric(20,10) not null default 1 check (fx_to_inr > 0),
  cost_inr numeric(18,2) not null default 0,
  selling_price_inr numeric(18,2) not null default 0,
  gross_margin_pct numeric(7,4) not null default 0,
  valid_until date,
  sent_at timestamptz,
  accepted_at timestamptz,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  unique(company_id, quote_number, version)
);

create table if not exists public.quote_items (
  id uuid primary key default gen_random_uuid(),
  quote_id uuid not null references public.quotes(id) on delete cascade,
  item_type text not null,
  description text not null,
  quantity numeric(12,2) not null default 1,
  unit_cost numeric(18,2) not null default 0,
  currency char(3) not null default 'INR',
  fx_to_inr numeric(20,10) not null default 1,
  line_total_inr numeric(18,2) not null default 0,
  sort_order integer not null default 0
);

create table if not exists public.itineraries (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  quote_id uuid references public.quotes(id),
  booking_id uuid,
  title text not null,
  destination text not null,
  start_date date,
  end_date date,
  version integer not null default 1,
  status text not null default 'Draft',
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.itinerary_days (
  id uuid primary key default gen_random_uuid(),
  itinerary_id uuid not null references public.itineraries(id) on delete cascade,
  day_number integer not null check (day_number > 0),
  day_date date,
  title text,
  description text,
  unique(itinerary_id, day_number)
);

create table if not exists public.suppliers (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  legal_name text not null,
  trading_name text,
  country text,
  city text,
  supplier_type text not null default 'DMC',
  email text,
  phone text,
  website text,
  services text[] not null default '{}',
  payment_terms text,
  status text not null default 'Prospect' check (status in ('Prospect','Active','On hold','Blocked')),
  internal_rating numeric(3,2) check (internal_rating between 0 and 5),
  notes text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.supplier_contacts (
  id uuid primary key default gen_random_uuid(),
  supplier_id uuid not null references public.suppliers(id) on delete cascade,
  full_name text not null,
  job_title text,
  email text,
  phone text,
  is_primary boolean not null default false
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  booking_reference text not null,
  customer_id uuid references public.customers(id),
  accepted_quote_id uuid references public.quotes(id),
  destination text not null,
  departure_date date,
  return_date date,
  travellers integer not null default 1 check (travellers > 0),
  status text not null default 'Draft' check (status in ('Draft','Pending Confirmation','Confirmed','In Travel','Completed','Cancelled')),
  selling_price_inr numeric(18,2) not null default 0,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(company_id, booking_reference)
);

-- Add the booking relationship after bookings exists (itineraries is created earlier).
do $do$ begin
  if not exists (select 1 from pg_constraint where conname = 'itineraries_booking_id_fkey' and conrelid = 'public.itineraries'::regclass) then
    alter table public.itineraries add constraint itineraries_booking_id_fkey
      foreign key (booking_id) references public.bookings(id) on delete set null;
  end if;
end $do$;

create index if not exists itineraries_booking_idx
  on public.itineraries(booking_id) where booking_id is not null;

create table if not exists public.booking_services (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  supplier_id uuid references public.suppliers(id),
  service_type text not null,
  description text not null,
  service_date date,
  supplier_cost numeric(18,2) not null default 0,
  currency char(3) not null default 'INR',
  fx_to_inr numeric(20,10) not null default 1,
  cost_inr numeric(18,2) not null default 0,
  confirmation_reference text,
  status text not null default 'Pending'
);

create table if not exists public.financial_transactions (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  booking_id uuid references public.bookings(id),
  transaction_type text not null check (transaction_type in ('Income','Expense','Refund','Commission')),
  description text not null,
  original_amount numeric(18,2) not null check (original_amount >= 0),
  original_currency char(3) not null,
  fx_to_inr numeric(20,10) not null check (fx_to_inr > 0),
  amount_inr numeric(18,2) not null check (amount_inr >= 0),
  fx_rate_date date not null,
  status text not null default 'Draft' check (status in ('Draft','Pending Approval','Approved','Posted','Paid','Rejected','Reversed')),
  prepared_by uuid references auth.users(id),
  approved_by uuid references auth.users(id),
  approved_at timestamptz,
  created_at timestamptz not null default now(),
  check (approved_by is null or approved_by <> prepared_by)
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  title text not null,
  description text,
  department text,
  assigned_to uuid references public.staff_profiles(id),
  due_at timestamptz,
  status text not null default 'Open' check (status in ('Open','In progress','Blocked','Completed','Cancelled')),
  created_by uuid references auth.users(id),
  completed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.approval_requests (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  entity_type text not null check (entity_type in ('Quote','Payment','Expense','Refund','Booking')),
  entity_id uuid not null,
  requested_by uuid not null references auth.users(id),
  assigned_approver uuid references auth.users(id),
  status text not null default 'Pending' check (status in ('Pending','Approved','Rejected','Withdrawn')),
  decision_note text,
  decided_by uuid references auth.users(id),
  decided_at timestamptz,
  created_at timestamptz not null default now(),
  check (decided_by is null or decided_by <> requested_by)
);

create table if not exists public.exchange_rates (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  currency char(3) not null,
  rate_to_inr numeric(20,10) not null check (rate_to_inr > 0),
  rate_date date not null,
  source text not null,
  created_at timestamptz not null default now(),
  unique(company_id, currency, rate_date, source)
);

create table if not exists public.documents (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id),
  storage_path text not null,
  file_name text not null,
  mime_type text,
  file_size_bytes bigint check (file_size_bytes is null or file_size_bytes >= 0),
  customer_id uuid references public.customers(id),
  lead_id uuid references public.leads(id),
  quote_id uuid references public.quotes(id),
  booking_id uuid references public.bookings(id),
  supplier_id uuid references public.suppliers(id),
  financial_transaction_id uuid references public.financial_transactions(id),
  sensitivity text not null default 'Internal' check (sensitivity in ('Internal','Confidential','Restricted')),
  uploaded_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  check (
    (customer_id is not null)::integer +
    (lead_id is not null)::integer +
    (quote_id is not null)::integer +
    (booking_id is not null)::integer +
    (supplier_id is not null)::integer +
    (financial_transaction_id is not null)::integer = 1
  )
);

create index if not exists leads_company_stage_idx on public.leads(company_id, stage);
create index if not exists leads_assignee_idx on public.leads(assigned_to, created_at desc);
create index if not exists leads_followup_idx on public.leads(company_id, next_follow_up_at);
create index if not exists customers_company_name_idx on public.customers(company_id, full_name);
create index if not exists quotes_company_status_idx on public.quotes(company_id, status);
create index if not exists bookings_company_departure_idx on public.bookings(company_id, departure_date);
create index if not exists suppliers_company_country_idx on public.suppliers(company_id, country);
create index if not exists tasks_company_due_idx on public.tasks(company_id, due_at);
create index if not exists finance_company_created_idx on public.financial_transactions(company_id, created_at desc);
create index if not exists documents_customer_idx on public.documents(company_id, customer_id) where customer_id is not null;
create index if not exists documents_lead_idx on public.documents(company_id, lead_id) where lead_id is not null;
create index if not exists documents_booking_idx on public.documents(company_id, booking_id) where booking_id is not null;

alter table public.customers enable row level security;
alter table public.leads enable row level security;
alter table public.lead_activities enable row level security;
alter table public.quotes enable row level security;
alter table public.quote_items enable row level security;
alter table public.itineraries enable row level security;
alter table public.itinerary_days enable row level security;
alter table public.suppliers enable row level security;
alter table public.supplier_contacts enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_services enable row level security;
alter table public.financial_transactions enable row level security;
alter table public.tasks enable row level security;
alter table public.approval_requests enable row level security;
alter table public.exchange_rates enable row level security;
alter table public.documents enable row level security;

comment on table public.financial_transactions is 'Draft financial records only until immutable double-entry posting and approval workflows are implemented.';
comment on table public.documents is 'Metadata only. Configure a private Storage bucket and entity-level authorization before uploading files.';
commit;
