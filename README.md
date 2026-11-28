# Plan My Paradise Travels — CRM & Staff Portal

Premium internal workspace for Plan My Paradise Travels.

## Current build
- Sprint 1 HTML foundation preview
- Responsive Royal Navy & Champagne Gold visual system
- Staff workspace navigation and dashboard
- Lead pipeline overview, recent enquiry table, task checklist
- Quick-access workspace links
- Browser-session-only lead capture demonstration

## Important
This is a front-end prototype with illustrative data. It is **not yet connected to live Supabase Auth or business tables**. Do not enter real customer, passport, payment, or other sensitive information. Authentication, role-based access, secure RLS policies, and backend integration must be completed and tested before staff use.

## Run locally
Open `index.html` in a modern browser. No build tooling is required for this HTML preview.

## Planned architecture
- Frontend: React + TypeScript progressive migration (HTML prototype retained as reference)
- Backend: existing Supabase project (Postgres 17, Sydney region)
- Hosting target: Cloudflare Pages (not deployed)
- Currency base: INR
- Access: individual staff accounts, capability-based permissions, database-enforced RLS

## Build sequence
1. Foundation and access controls
2. Leads and customers
3. Quotes and itinerary builder
4. Suppliers, bookings and operations
5. Documents and finance
6. Executive dashboard and AI-assisted workflows
