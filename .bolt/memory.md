# Project memory

## Product intent & audience

- Arabic-speaking users (assistant responds in Arabic); ERP-style app with invoicing, printing, WhatsApp sharing, offline sync.
- Stack: Vite + React frontend, TypeScript, Bun (bun.lock; npm fails on peer deps), Drizzle ORM with local migrations (8 files), hosted Postgres database.
- Project is a Lovable clone detached from its original Lovable project/database.

## Brand personality & voice

- Arabic user-facing communication; professional, thorough audit-style reporting.

## Visual design & UX direction

- Print-oriented pages exist with escaped HTML rendering (no HTML injection).
- Preview flow uses sessionStorage with strict message origin validation.

## Decisions, constraints & rationale

- Package management via Bun (npm cannot resolve peer dependency tree).
- Type-level cast with explanatory comment used in `src/lib/erp/outbox.ts` for Browser lock-request type mismatch; typecheck now clean.
- Security posture verified: admin-permission checks before user create/delete/password change; service key never exposed to client; `SECURITY DEFINER` DB functions validate roles internally, set search_path, reject negative values and zero quantities in invoices.
- Auth redirects use hardcoded origin, not user input; `dangerouslySetInnerHTML`/`document.write` usages audited as safe (escaped/initialized data).
- Test suite: 118 passing, 10 intentionally skipped (require live DB).

## Open questions & assumptions

- **Blocked: hosted DB is empty and the base schema is missing.** The 8 local migrations are all `ALTER TABLE` edits assuming pre-existing tables; the base schema (54 tables, 30+ views, 30+ PL/pgSQL functions like `can_write`, `has_role`, `assign_code`) exists nowhere in the project. `drizzle/schema.ts` is intentionally empty; generated `types.ts` describes the schema but isn't executable SQL. Applying migrations now fails on first line.
- Resolution paths (awaiting user): export base schema (SQL / first migration) from the original Lovable project's Supabase panel and paste it here, OR manually rebuild the schema from `types.ts` (large, error-prone since business logic lives in DB functions).
- After schema lands: apply base SQL → 8 migrations → seeds → deploy-ready.
- 6,262 lint formatting warnings (auto-fixable, non-blocking) — decide whether to apply a single formatting pass.
- Unclear how schema installation is triggered at app bootstrap (was being investigated).