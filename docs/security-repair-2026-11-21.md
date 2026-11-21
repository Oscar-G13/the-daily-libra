# Security repair — November 21, 2026

Public referral URLs previously interpolated the route parameter into executable script text. Referral identifiers now have a bounded character allowlist, and a client component stores the value without generating script source. Next.js route parameters are awaited for the patched Next 15 release.

The existing own-row users policy also permitted changing administrative, subscription and moderation fields. Migration `020_account_privilege_guard.sql` rejects those writes from browser database roles and removes browser write privileges on subscriptions. Trusted service-role webhooks and authenticated admin server routes retain their write path. Apply this migration to the application's production database as part of release; this audit could not identify an accessible production deployment for this repository and did not apply it to another project's database.

The referral regression tests passed. The database regression uses an isolated PostgreSQL container with no network or host ports: four privilege-escalation attempts fail, while ordinary profile edits and trusted billing writes succeed. Run it with `python3 scripts/test-account-privilege-guard.py` on a development host with Docker. It never connects to a configured application database.

All committed lockfiles pass their package-manager vulnerability audit. The Next 15 production compilation, type checks and prerender completed using clearly nonfunctional build-only Supabase configuration. The standard build still encounters preexisting repository-wide formatting errors in ESLint/Prettier; the production build check used `--no-lint` without changing the repository's lint gates. No Stripe API request, charge or live webhook delivery was performed by these checks.
