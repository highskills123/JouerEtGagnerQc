# V14 test candidate: account and reward security

This folder is not a deployed backend. The updated setup.sql is for a NEW isolated USD project only, not an upgrade for an existing project. Do not run the fresh schema on a real database, relabel CAD, enable live mode, sign a provider contract or transfer money. A separately reviewed, tested migration is needed for any existing schema.

- Production Supabase Auth must have **Confirm Email** enabled (disabled would mark unverified addresses confirmed by configuration), anonymous sign-in disabled, custom SMTP, appropriate signup and recovery rate limits, and abuse protection. See https://supabase.com/docs/guides/auth/general-configuration and https://supabase.com/docs/guides/security/production-checklist.
- Private SQL account guard reads server-owned auth.users fields, checking a confirmed non-anonymous email and ban state, rather than trusting editable metadata; client also fails closed on legacy dashboard schemas. User sessions stay in memory; no password/token saved in local storage. Auth transport and confirmation are not yet linked to a live test tenant.
- Private risk hold blocks cash reward credit, withdrawal reservation and paid resolution, not account ledger reading or rejection/restoration. The hold table is inaccessible to authenticated clients and requires a trusted operator. Until a transactional administrative hold-placement endpoint and concurrency tests exist, live operation remains blocked; any reviewed hold change must lock the corresponding account row before modifying its hold. A shared normalized PayPal email with another pending/paid request fails with a generic review message; a transaction advisory lock serializes the check. This is an abuse signal, not proof of fraud; legitimate shared recipients need a reviewed exception flow rather than an irrevocable ban.
- Never credit cross-account clients, unverified callbacks or pending funds. Backend remains disabled by default; existing admin credit is manual, still requires external reconciliation before use. Partner fixtures do not reach this SQL. Rate limits, provider-approved device/IP risk signals with privacy review, account-recovery and session-revocation behavior, durable callback routing/report reconciliation, payout funding and automated hold operator workflow are next. No assumption that one email = one person.
- CI backend-security runs actual SQL against a disposable Postgres 16 service with fixture Auth rows and a trusted simulated UID function. It does not prove a real Supabase Auth configuration, actual email delivery, production concurrency across provider endpoints, or phone tests. No live project touched.

## V16 settlement evidence

Trusted database-only helpers require the receipt and exact provider/event/user/net USD cents before the existing admin credit RPC can award 40%. Do not expose these helpers to app clients, and do not insert anything solely on a client claim or callback. A future approved provider reconciler must authenticate independent reports and actual received funds, using a restricted server identity and local tests. Exact duplicate receipt events are idempotent; mismatches fail. Same account row plus event advisory transaction lock prevents settlement/credit/reversal races; a reversal before settlement is terminal. A reversal after a credit creates a review hold without deleting history or automatically debiting a paid reward. Resolving legitimate reversals and matching individual liability to actual receipts remains a separate reviewed process; there is no automatic payout or debt collection. The admin screen requires v16 server schema. This is a new database candidate, not a migration or real activity.

## V21: independent transaction validation (CI only)
The Python runner creates synthetic accounts in the same disposable Postgres 16 fixture, uses distinct psql sessions, verifies actual blocking via pg_blocking_pids before commit, and asserts exact balances, count of requests, credit history and reversal review. It does not connect to a hosted Supabase tenant, authenticate real users or process real funds. All six races must pass with PE_SQL_CONCURRENCY_OK.

## V24: client session isolation
Supabase session guidance: https://supabase.com/docs/guides/auth/sessions . The client keeps tokens in memory, rejects refresh responses with changed account ID, clears cached account data on authorization or dashboard compatibility failure, discards late responses after session change, and does not retry ambiguous authenticated mutations. These tests mock transport; actual email delivery, login, refresh rotation, server-side revocation and short JWT expiry must be validated in a dedicated approved QA tenant. Client cleanup is not a substitute for server-side authorization or session revocation.

## V25: revoked session guard (isolated SQL contract)
Each authenticated RPC passes through the private me() helper, verifying the trusted
JWT session_id UUID against auth.sessions.id and user_id before reading or mutating
the app account. The Auth user verification and risk checks remain. The check
blocks tokens whose session row was deleted before the request; it does not
cancel an already-authorized in-flight transaction, replace JWT signature/expiry
validation, or prove all configured inactivity/time-box limits have elapsed.
Official guidance: https://supabase.com/docs/guides/auth/sessions .
The CI stub is synthetic, not a real Auth service. No live migration. Validate
session revocation and gateway error handling on an authorized QA tenant before use.
