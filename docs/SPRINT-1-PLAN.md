# Sprint 1 — Foundation

## Objective
Create a secure, responsive staff workspace foundation for Plan My Paradise Travels without disturbing the existing `main` branch.

## Current delivery
- React + TypeScript + Vite application shell.
- Royal Navy and Champagne Gold visual system.
- Responsive desktop/mobile navigation.
- Overview dashboard with clearly marked illustrative sample metrics and activity.
- Placeholder routes for planned modules.
- No production authentication or database writes yet.

## Next implementation sequence
1. Confirm and document the existing Supabase schema before making any database changes.
2. Implement Supabase client configuration using only the publishable/anon key in the browser and strict RLS.
3. Build staff sign-in, invite-only onboarding, session handling, and profile loading.
4. Map existing roles and permissions to capability checks.
5. Add tests for authentication guards and role-based navigation.
6. Review Supabase advisors and validate deny-by-default access before connecting real records.

## Security boundaries
- Never commit `.env`, access tokens, service-role keys, passwords, or customer data.
- No public self-registration.
- Do not expose passport/identity documents in this frontend foundation.
- No production deployment or schema migration is part of this commit.
- Dashboard values in the initial shell are demo placeholders, not live company data.

## Design direction
- Royal Navy and Champagne Gold.
- Premium, restrained, readable layout.
- Mobile-first responsive behavior.
- Preserve Founder-CEO Academy as a planned module.
