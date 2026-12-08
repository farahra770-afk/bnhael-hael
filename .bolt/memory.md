# Project memory

## Product intent & audience

- Arabic-speaking users (assistant responds in Arabic); ERP-style app with invoicing, printing, WhatsApp sharing, offline sync.
- Stack: Vite + React frontend, TypeScript, Bun (bun.lock; npm fails on peer deps), Drizzle ORM with local migrations (8 files), hosted Postgres database.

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

- **Hosted database is completely empty** despite 8 ready local migration files — migrations must be applied to hosted DB before deployment; app will not work until then. This is the top next step.
- 6,262 lint formatting warnings (auto-fixable, non-blocking) — decide whether to apply a single formatting pass.
- Unclear how schema installation is triggered at app bootstrap (was being investigated).