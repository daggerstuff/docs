# Coaching data flow — local rehearsal only

Source audit, December 20, 2026. This describes the development-only route and disposable PostgreSQL schema, not a deployed Worker, tested vendor configuration, or privacy approval. Use fictional inputs only.

| Boundary | Data handled and retained |
|---|---|
| Browser → Astro | The message route accepts trainee text and resolves the session identity on the server before persisting the message (`messages.ts:148–213`). The coach route takes the session UUID in the URL, not transcript text or claimed identity in the body. It resolves the authenticated user internally; POST also checks origin. Responses use `private, no-store` and return only the cited turn UUID and skill on success (`coach.ts:19–56`). No-store is not a telemetry or browser recording control. |
| Astro → PostgreSQL | Migration `017_training_session_messages.sql:1–12` stores turn UUID, session UUID, trainee UUID, text and timestamps. `rehearsal.sql:2–29` stores assignment tenant, trainee/faculty IDs, opening text, release, expiry, revocation and epoch. The view derives the ordered transcript and revision. `coach_result` stores scope, lease, ticket and, on completion, cited turn UUID and skill; it does not copy transcript or generated prose. The route checks scope again at completion and retrieval (`coach.ts:55–74,105–121`). |
| Astro → private inference | `coach.ts:76–94` sends release, fictional opening and trainee text with ordinal aliases and roles, authenticated by a server-only bearer over loopback. No user, tenant, session or turn UUID is included in the inference body. `ai/inference/api/coach_local.py:19–42` handles the payload in process, with no application persistence or standard per-request handler logs. `training_coach.py:62–73,107–132` checks the transcript against the reviewed allowlist before generation and returns only the validated structured answer. Process stderr, crash dumps and host collectors were not inspected dynamically. |
| Auth and telemetry | Session validation can call the configured identity provider's `/userinfo` (`apps/web/src/lib/auth/session.ts:73,384`); the coach transcript is not part of that lookup. The coach route returns generic failures rather than upstream bodies (`coach.ts:94–106,123–135`). The message route can log a raw database error object (`messages.ts:235`); PostgreSQL error details may contain row values. Shared browser Sentry setup enables logs and configures Replay (`sentry.client.config.ts:26–31,48–49`). No training-route replay exclusion or end-to-end scrubbing proof was established here. URL paths can contain session IDs; console errors, HTTP breadcrumbs, access logs and database diagnostics require separate verification. |

Web route references above are under `apps/web/src/pages/api/training/sessions/[sessionId]/`.

## Visibility is not deletion

- Expiry and revocation remove the assignment from the view. Assignment updates rotate the epoch; a transcript change invalidates the old revision for lookup. None of these operations deletes source text, obsolete results or failed lease rows. The 30-second lease permits a retry, not purge. Clearing the release pin likewise hides data rather than deleting it.
- Schema cascades delete messages when their parent session or trainee user is deleted; deleting a session also deletes its rehearsal assignment and, through it, coaching results. Deleting an assignment alone removes results but leaves the messages. The rehearsal assignment’s trainee/faculty UUIDs and the result’s cited turn UUID have no direct foreign keys to those rows (`rehearsal.sql:2–20`). Do not assume a user or turn deletion reaches the whole graph. The prior disposable SQL check verified the session cascade only; it did not verify an operator or user deletion workflow.
- No retention interval, scheduled purge or end-to-end deletion/restore procedure is established for these records. No conclusion was reached about retained copies in backups, WAL, traces, vendor systems, or offline review packets.

## Release blockers and next verification

1. **Web / SRE:** raw DB-error logging was removed from message handling (`messages.ts` emits fixed labels), but `session-api.ts`, `annotation.astro` and `training-session.js` still log raw error objects or session data (see [evidence/privacy-local-2026-12-26.json](evidence/privacy-local-2026-12-26.json)). Training content is excluded from replay and request/body capture in the local rehearsal, and synthetic canaries passed on the loopback stack. Still open: send canaries through success, invalid-input and failure paths on the **isolated deployed** stack and inspect deployed app and DB logs, traces, replay and outbound events for text, auth headers, cookies and identifiers before accepting the telemetry gate.
2. **Data / privacy owners:** approve per-store retention and deletion rules, including stale leases/results, backup expiry, restore-time reapplication of deletions, and offline packets. Implement the scoped workflow and verify it on disposable data: delete one participant/session, prove unrelated records survive, and prove a restored backup does not resurrect accessible records.
3. **Platform / privacy owners:** document the actual private upstream, service authentication, storage and telemetry destinations, regional processing and operator access on the pinned deployment. Obtain institutional review and agree response procedures for accidental real disclosures before enabling live access.

## Diagnostic regression — December 20, 2026

The message route now emits a fixed error label for unavailable DB connections
and for deadlines. The focused fixture injected canaries into both the DB error
message and its row detail and observed exactly one fixed console diagnostic,
a generic 503 body, and the unchanged `Retry-After`. The deadline fixtures also
emitted only the fixed deadline label. Session route suite: 47 passed, one
optional SQL test skipped.

This sampled the route's console and HTTP response, not collector output. The
existing disposable browser runner discards Astro stdout/stderr and does not
capture trace or Replay envelopes. Browser console, DB-server logs, exported
traces, Replay, and vendor ingestion remain uninspected; no claim of absence is
made. Before release, capture these channels to a local-only sink and reject
outbound vendor delivery during the canary rehearsal.

## Isolated telemetry rehearsal — December 20, 2026

Ran `COACH_TELEMETRY=1` with only loopback enabled in a Linux network namespace,
fixture identity, stub inference and disposable PostgreSQL over a Unix socket.
Both Sentry DSN overrides pointed at a local collector. The first navigation
attempt timed out before the canary was submitted. The retry completed the
browser journey and dropped its disposable database.

| Channel | Observation |
|---|---|
| Astro stdout/stderr | 49 stdout and 20 stderr chunks. The synthetic session UUID appeared on stdout. No literal transcript or fixture credential matched in either stream. No dedicated server log control was injected. |
| Browser console | 17 entries, including the explicit console control. The session UUID appeared; no literal transcript or fixture credential matched. |
| Local Sentry collector | 11 envelopes; trace items and the console control arrived. Envelope bodies contained the transcript canary, session UUID and at least one fixture credential. No such literal matched collector request headers. The probe did not attribute the matches to individual item types; it does not establish that a trace item itself contained the credential. |
| Replay / PostgreSQL logs | No Replay item observed; no DB-server log capture or control. Both remain unverified. Vendor delivery was intentionally blocked. |

**Baseline failed; local Sentry export is now contained.** An item-level rerun found all three canaries in transaction items (8 transaction items, 1 standalone span, 2 session items). No payloads or credential values were printed. The dedicated Astro dev process now skips Sentry instrumentation when `COACH_RELEASE` is set, even when given collector DSNs. The isolated regression must receive exactly one synthetic collector control envelope and no SDK envelopes. It passed the browser persistence and access checks and removed the disposable database.

A follow-up traced Astro's informational request logger to full pathnames. With `astro dev --silent` in the disposable runner, neither Astro stream matched any of the three canaries (31 stdout and 19 stderr chunks; no dedicated Astro controls). Chromium DevTools classified the remaining session UUID matches as native network diagnostics. The browser console control arrived; neither transcript nor fixture credentials matched. Do not strip browser diagnostics from the probe or change access-denial status codes to make this pass: authenticated session URLs still contain the UUID and must not be collected by support tooling or Replay without a separate review.

The local PostgreSQL server log contained the explicit `RAISE LOG` control tagged with the disposable database name. No transcript, session UUID, or fixture credential matched in the database-prefixed portion of the last 2,000 lines. This is bounded evidence for the observed successful journey (`log_statement=none`, `log_min_duration_statement=-1`), not proof for unprefixed continuation lines, arbitrary errors, or deployed databases. Sentry again received only its explicit collector control. Enabled Replay and deployed telemetry remain unverified.

### PostgreSQL error-path probe

Two disposable databases exercised an extended-protocol bound synthetic transcript that violated a CHECK constraint. The probe inspected newly appended server-log bytes, checked file identity and length, and included continuation lines belonging to database-prefixed entries. It emitted only match flags, not log payloads. Under default error verbosity, the positive log control, its multiline continuation, and the constraint error were all detected. PostgreSQL logged the bound value in the failing-row `DETAIL`, despite `log_parameter_max_length_on_error=0`. It did not appear in the logged statement or continuation lines.

With `log_error_verbosity=terse` set only for the second disposable connection, the control and constraint error still arrived, but the synthetic value did not. Both databases were removed. This demonstrates one error path and one candidate mitigation, not coverage for error messages with embedded values, other constraints, extensions, collectors, or managed production logging. Before live use, verify equivalent settings and error-path canaries through the actual database role and every log destination. No shared cluster configuration was changed.

An extended probe applied migration 017 to disposable databases with minimal parent tables and ran bound inserts as a verified non-superuser. Invalid UUID conversion, foreign-key rejection, and NOT NULL rejection all logged errors under both default and terse verbosity. The database-tagged positive control arrived in both runs; its DETAIL continuation arrived only under default verbosity. The synthetic transcript matched under default verbosity but not terse. **Terse still logged the malformed bound UUID value in the primary error message.** The synthetic session UUID also matched both runs, but the probe included it as a SQL literal in the malformed-UUID statement, so that match cannot establish bound session UUID exposure under terse. The app validates UUIDs and requires message content before the write; these database-boundary probes do not demonstrate a route bypass. No shared settings changed; both databases were dropped. This does not test deployed roles, collectors, or all error classes. Do not rely on terse verbosity alone to scrub errors; verify input validation and destination-level controls before live use.

The authenticated message POST now validates session and submission UUIDs and transcript content before the PostgreSQL-backed identity lookup. Invalid JSON, missing/non-string content, blank or overlong content, and NUL characters return 400 without identity resolution or a database call in route tests. An omitted submission header still uses the legacy derived key; a malformed supplied header now returns 400. A valid synthetic control returned 201 and reached the mocked parameterized insert. These regressions do not verify deployed logging destinations.

### Astro stream controls and malformed requests

A fresh loopback-only rehearsal used fixture identity, stub inference, and disposable PostgreSQL. The valid browser submission returned 201 and an independent SQL query found the exact transcript under the assigned trainee. Four authenticated malformed requests (session UUID, submission UUID, invalid JSON, and overlong content) returned 400; PostgreSQL still contained exactly one message. The Astro process emitted distinct startup controls: stdout (32 captured chunks) and stderr (19) each contained its own control and neither contained the literal transcript canary, session UUID, or fixture credentials. The collector received only its control; Chromium native network diagnostics still included the session UUID. Teardown removed the disposable database. This covers literal matches in the isolated silent Astro process for these requests, not transformed values, deployed logging, enabled Replay, or real Auth0 and inference.

### Training browser telemetry exclusion

The shared browser Sentry bootstrap previously initialized tracing, logs and error capture on training pages and scheduled Replay (including on error) and the Feedback support widget. The earlier transaction canary proves the shared capture path can carry training data; it does not attribute exposure to Replay or Feedback. The bootstrap now skips SDK initialization and deferred integrations on training pages, training API paths, and undecodable paths. The shared error hook drops errors with a training request URL before any event logging. No browser diagnostic or HTTP denial behavior was changed.

Isolated synthetic SDK-boundary tests verified no initialization or deferred Replay/Feedback on training paths and normal initialization on a non-training control. They do not verify SDK-enabled browser uploads, navigation from an already instrumented document, server transactions/spans/logs, context-free errors, third-party support collection, or deployed destinations. Keep the local rehearsal's broader Sentry disablement and the release privacy gate in place.

### SDK-enabled loopback rehearsal

With the SDK enabled and external network egress blocked, an uncaught browser error on `/about` reached the collector. The training-page error marker did not appear after full-document navigation from `/about` or a fresh-tab direct load, within the observation window. Same-document transitions and Replay remain unverified. Of 16 collected items (2 events, 2 sessions, 12 transactions), transaction bodies matched all three synthetic canaries: transcript, session ID, and fixture credential. Envelope headers did not match. Native Chromium network diagnostics still matched the session ID. The browser save, citation, reload, and access-denial checks passed with fixture identity and stub inference; the disposable database was removed. The privacy gate fails for this SDK-enabled configuration. The probe now exits nonzero on sensitive collector matches; that exit-code change was syntax-checked, not rerun. Keep the blanket exclusion for normal rehearsal. Next: attribute matching transactions to their emitting runtime and block sensitive fields before export.

#### Node export containment and rerun

Before the fix, the stricter probe exited 1: all 11 transactions arrived without a browser Origin header and that group matched all three canaries. The `/about` error arrived with the browser Origin. After disabling Node server tracing and defensively dropping transaction and log exports in `sentry.server.config.ts`, the same probe exited 0: five envelopes (two events including the collector control, two sessions, one browser transaction), zero transcript/session/credential matches in bodies or headers, and the `/about` browser error arrived. The disappearance of the no-Origin transaction group after the Node-only change attributes the observed leak to Node instrumentation. Browser persistence, citation, reload, and denials passed; native network diagnostics still matched the session ID. The disposable database was removed. This verifies the exercised local path only; Node performance telemetry is disabled across routes. Context-free errors, same-document navigation, Replay, and deployed runtimes remain unverified.

### Cited-turn deletion rehearsal — December 21, 2026

In a fresh disposable PostgreSQL schema with fixture authentication and inference,
committed deletion of a cited turn cascaded to its stored coaching result.
An independent connection found no result citing the deleted turn and confirmed
that the other message remained. The trainee route returned 404. All six focused
coach tests passed, including the independent-connection integration test.

This verifies removal from live rehearsal tables only. It does not prove removal
from WAL or backups, deletion of results citing a different turn, participant-wide
erasure, retention scheduling, or safe restore. The rehearsal SQL provisions fresh
databases; it does not migrate or remediate existing installations.

### Same-document navigation — December 21, 2026

The loopback-only SDK probe started on `/about`, verified that an uncaught
error reached the collector, then changed the path to the training session
using `history.pushState` and raised a second synthetic error. The original
configuration exported the session UUID in a browser transaction. A path-based
transaction filter also failed: a public-page transaction can retain data from
a later private navigation.

After disabling browser transaction export globally, the probe passed. Seven
envelopes arrived, including the public browser error and explicit collector
control; no envelope body or header matched the transcript, session UUID, or
fixture credentials. Native Chromium network diagnostics still included the
session UUID. Malformed requests and access denials retained their original
status codes; the fixture journey and teardown passed. All 99 Sentry and
training-session tests passed with disposable PostgreSQL enabled.

No Replay items arrived, so this is not evidence that an active Replay is safe.
Context-free server errors and deployed telemetry remain unverified.

### Context-free Node error filter

Node Sentry now drops error events without a request URL before applying the
shared training-path filter. At the SDK initialization boundary, a synthetic
context-free event was rejected and a public-request control was retained.
The focused Sentry and training-session suites passed 100 tests across 12 files
with disposable PostgreSQL enabled. This tests the configured hook, not live
transport. A loopback server-error positive control and an active Replay
positive control are still required; deployed telemetry is unverified.

### Live Node errors and active Replay

With external egress blocked, the Node SDK exported a synthetic `/about`
request-context event. It did not export the transcript or session UUID from
an exception thrown and caught in a startup callback outside any request.
The positive control supplies request metadata explicitly; this does not test
Astro's automatic request attribution. Legitimate Node errors lacking a
request URL are also dropped from Sentry.

The active Replay baseline first delivered a public recording, then exercised
same-document training navigation and direct training entry. It failed: three
Replay events and three recordings arrived, with the training UUID present in
both item categories. No literal transcript or fixture credential matched.
`COACH_REPLAY_BASELINE=1` enables this intentionally failing comparison only
with the isolated SDK probe and loopback fixture DSN.

Replay is now disabled outside that explicit baseline. The isolated containment
rerun passed: ten envelopes, including public server and browser controls,
with no Replay items and no transcript, session UUID, or fixture credential in
collector bodies or headers. Native Chromium network diagnostics still
contained the session UUID; malformed requests, denials, persistence and
teardown passed. This verifies disabled Replay locally, not safe active Replay
or deployed telemetry.

### Existing-schema upgrade and trainee-session purge

`db/migrations/024_coach_result_turn_cascade.sql` upgrades an existing rehearsal schema. It does not provision coach tables on installations without them. The validated foreign key rejects pre-existing orphan citations rather than silently deleting them; investigate and reconcile those rows before retrying. Rollback drops only the upgrade constraint, not the fresh-schema constraint, and does not restore previously deleted rows.

Disposable PostgreSQL verified upgrade, rollback and reapplication with populated results. Deleting one cited turn removed its result but retained a historical result citing another turn. Deleting the seeded trainee's training sessions then removed that session's remaining messages, assignment and results. This is live-table evidence only: faculty-wide and account-wide erasure, retention scheduling, and WAL/backup expiry or deletion replay after restore were not verified. Do not restore a pre-deletion backup into service without an independently verified process to reapply deletions.

### Pre-deletion logical backup and offline restore replay

`bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` passed against disposable PostgreSQL. Two separate post-backup source deletes removed two synthetic messages and their citing results. Restoring the earlier dump resurrected all four rows. The offline reconciler compared the journal with a separate fixture receipt from the committed source deletes and required contiguous markers through the fixture high-water mark. Missing, incomplete, gapped, wrong-tenant, wrong-scope, malformed, and duplicate journals each returned nonzero without a success receipt and preserved both messages and both results. Complete replay removed all four rows; a second replay was idempotent. The harness exited zero after confirming all controls and removed the databases and temporary files.

This verifies a two-deletion fixture, not a durable production ledger. The source turn delete (including its citing-result cascade) and its outbox row now commit together; an explicit rollback verified both original message/result pairs remained and no outbox row survived. A separate connection confirmed each source deletion for the fixture witness. The witness file is still emitted after commit: if unavailable, reconciliation refuses to proceed, rather than inferring that there were no deletions. Empty journal after confirmed commits, a truncated journal with a matching lowered watermark, and unavailable witness each returned 1 with no receipt and retained both restored pairs, as did all seven earlier controls. The harness exited 0. The loss control simulates an unavailable export; it does not demonstrate a committed atomic delete losing its source outbox row. This is not production ledger or trusted-watermark proof and does not cover WAL/PITR, replica retention, provider-identity deletion, or production traffic gating. Before opening a restored database to traffic, apply and reconcile deletions committed after the restore point using an independently retained, access-controlled deletion ledger. This rehearsal does not establish that such a ledger exists, nor does it verify participant-wide erasure, WAL/PITR, replica or backup expiry, or production restore authorization.

### Local HTTP load and assignment stop

With `COACH_LOAD=1`, `scripts/testing/run-coach-browser.sh` runs the actual Astro HTTP routes against disposable PostgreSQL, using a synthetic identity provider and stub inference. The load mode requires a loopback-only network namespace. An initial single-source run hit HTTP 429; the measured run modeled separate fixture clients with benchmark-only IP labels without changing application limits. It does not establish shared-IP burst capacity.

Each level attempted 180 new message/feedback pairs with separate seeded assignments across two synthetic tenants. All 540 returned matching message citations. Each successful pair was retried and returned identical feedback. Independently queried result counts matched successes with no duplicate result rows. At each level all 360 cross-tenant GET/POST checks returned 404.

A saved result was readable before revocation. Both GET and POST returned 404 within 249 ms of initiating revocation (56 ms after the SQL command returned). This is one observation for one assignment, not fleet-wide disable, in-flight inference cancellation, or deployment rollback evidence.

### Participant account erasure and restore ledger requirements

`bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` passed against disposable PostgreSQL. Account-only deletion hit the sessions foreign key. In one transaction, deleting the target's synthetic training sessions then the account removed the target messages, assignments, and citing results; the unrelated trainee's account, session, message, assignment, and current result survived. Faculty reassignment rotated the assignment epoch before account deletion. The former faculty UUID no longer appeared on an assignment and the prior result was no longer current, while the trainee's message and historical result remained. This was a SQL-level fixture, not an Auth0 revocation, full-schema account purge, or production deletion endpoint. Do not delete trainee-owned records when removing a faculty account.

A production ledger must be retained separately from restorable snapshots, encrypted, access-controlled, and audited. Use separate least-privilege roles for recording deletions and replaying them; store only tenant, opaque target identity, scope, and a durable commit-linked ordering marker, never transcript text. Record committed removals atomically with the deletion or via a transactional outbox whose delivery and gaps can be reconciled. Retain records through the oldest eligible backup, replica, or PITR restore point plus the approved reconciliation window; privacy and operations must approve the actual retention schedule and audit access. Before permitting traffic, reconcile every deletion after the restore watermark through a verified ledger high-water mark, verify target absence, and fail closed on missing ranges, mismatched tenant scope, or unavailable evidence. Production ledger storage, coverage, retention, provider identity deletion, and WAL/PITR behavior remain unverified.

### Schema-level deletion capture (local verification)

Migration 025 captures row deletes on `training_session_messages`, including FK-driven deletes, without storing transcript text. A transactional cursor serializes marker assignment and rolls back with the deletion. `TRUNCATE` is rejected. Tenant is nullable when assignment is missing or already removed by a cascade; these rows must be reconciled against independent scope evidence, not silently skipped. Rollback preserves history but disables capture, so any rollback window must be treated as unverified before replay. Privileged DDL and owners remain outside the append-only permission model.

The disposable harness upgrades a populated schema and exports under a SELECT-only role. Transaction-scoped role tests expect SQLSTATE `42501` for mutation by the reader and for reads or mutations other than INSERT by the recorder. Production role provisioning, protected off-snapshot evidence, a trusted independent watermark, WAL/PITR, and a traffic-enable gate remain unverified. Marker serialization can add contention to bulk deletes; no production capacity claim follows.

The backup now includes migration 025, so its restored ledger exists but contains no post-snapshot markers. Presenting that ledger alongside the independent two-commit witness fails closed. A non-superuser with only message DELETE successfully triggered a scoped append and received SQLSTATE `42501` for disabling the trigger, altering the message table, or inserting, updating, or deleting ledger rows directly. Deleting a parent session captured the FK-driven message removal; an unassigned session cascade explicitly produced a null-tenant entry. Replay rejected the actual cascade export even with a byte-identical witness and full marker count. That witness substitution is a format control, not independent attestation. All access and cascade probes used disposable databases; this does not prove tenant recovery for unscoped rows or gate a live restore.

### Cascade scope and retention floor (local verification)

Migration 025 backfills and maintains a restricted, last-known session-to-tenant mapping from `coach_assignment` when that table exists at migration time. It survives session and assignment deletion. The rehearsal verified that a parent session cascade uses the same tenant as a direct delete, a genuinely unassigned cascade still yields a rejected null-tenant export, and the independent witness rejects an altered tenant or scope. The mapping is not an independent witness or a historical ownership log; installations that create the assignment table later need explicit wiring and backfill before relying on it.

The ledger guard rejects updates, truncation, and deletes at or above `oldest_required` (default 1). The rehearsal set the fixture floor to 2, verified that a mixed-range purge raised `0A000` and preserved both rows, then removed marker 1 and verified idempotent replay of the retained range against the corresponding witness suffix. This suffix test runs after full replay; it does not admit an older backup after pruning. Migration rollback preserves the scope map, cursor, floor, and ledger guard while disabling capture. The harness does not derive the floor from production backup eligibility, enforce a mapping-erasure lifecycle, or protect against a privileged owner changing the policy or disabling triggers.

### Backup eligibility and fresh restore admission

`bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` exited 0. Migration 025 derives the required deletion floor from the earliest snapshot marker in the currently eligible backup windows. Purging rejects missing eligibility, a stale stored floor, and snapshot markers beyond the source cursor. After pruning marker 1, a fresh restore at marker 0 was rejected both when expired and when deliberately marked eligible again (each exit 1, no receipt, both message/result pairs unchanged). A separate fresh restore at marker 1 was admitted and replayed marker 2, reducing one message/result pair to zero.

The fixture also installs migration 025 before creating `coach_assignment`, verifies late scope wiring, and rejects deletion of a scope row while messages remain. The scope row is eligible for deletion only once the session, messages and ledger references are gone. No production catalog, authenticated backup manifest, WAL/PITR coverage, production traffic gate, or production scope purge was verified. Fixture catalog and witness are controlled by the rehearsal operator; they are not independent production attestations.

### Pinned restore manifest

The same rehearsal exited 0 with admission bound to a separately supplied manifest digest. The manifest binds the backup ID and snapshot marker, dump and retained witness digests, live source cursor, retention floor, and eligibility records, and the normalized schema-only dump digest. The schema digest includes function definitions, object owners, grants, and trigger settings; it does not attest cluster role memberships or prevent changes after the check. Thirteen admission controls exited 1 without a success receipt or changes to restored rows: missing manifest, directory in place of a manifest, mode-000 regular file under an unprivileged runner, expired manifest, manifest with more than 15 minutes remaining, wrong digest, repinned older marker, restored-DB-issued evidence, changed source eligibility, changed source ledger grant, disabled source capture trigger, changed capture function security mode, and missing restored scope. The eligible snapshot replayed successfully despite contradictory eligibility records in the restored database. The operator generated both the manifest and its pin; this does not prove independent attestation, authorization policy integrity, or enforcement by a deployed traffic gate.

### Scope retirement and local request admission

The disposable restore rehearsal passed after removing the trainee assignment before deleting the session. The message cascade still recorded the original tenant, and the retained ledger prevented scope deletion. After replacing the eligible restore points with a simulated post-deletion point and advancing the derived floor, the test pruned the target ledger history and removed the target scope. The unrelated session and scope survived. This does not retire actual backups or erase WAL, replicas, or identity-provider records.

The local coach GET and POST handler tests reject non-development mode, a malformed release digest, and a short service key before authentication, database access, or inference. This tests the local request path's existing gate; it does not bind deployed serving to the restore manifest or a verified replay receipt.

### Opt-in restored coach request admission

`COACH_RESTORE_MODE=required` makes the local coach GET and POST check
`COACH_RESTORE_MANIFEST`, `COACH_REPLAY_RECEIPT`, and the separately supplied
`COACH_REPLAY_RECEIPT_SHA256` before session authentication. The receipt is
newline-terminated with lines `coach-replay-v1`, disposable database name,
coach release digest, manifest digest, and `replayed`. The handler checks
manifest version and expiry, verifies both digest bindings and the release,
and checks the connected database name before authenticating. Ordinary
non-restore rehearsal does not enable this mode. Only a trusted operator
should supply the receipt after verified replay; the restore script does not
currently emit this route receipt or start Astro against the restored archive.
A database name is not a unique database instance identity. This check is not
production serving enforcement or independent source attestation.

`pnpm vitest run -c config/vitest.config.ts --reporter=verbose coach.test.ts`
returned `Tests 14 passed | 1 skipped (15)`. With `COACH_SQL_TEST=1`, peer
`PGUSER`, and `PGPASSWORD`, `PGSERVICE`, and `PGOPTIONS` unset, it returned
`Tests 15 passed (15)`. The three named configuration cases executed, as did
six receipt admission cases (missing, stale, manifest mismatch, receipt pin
mismatch, database mismatch, valid). These six use mocked query/auth; the
separate live SQL test covers the existing route race and isolation controls.

### Local logging cleanup and privacy regression — December 26, 2026

The message route emits fixed labels; the training session service, annotation
page and session page console still log raw error objects or session data.
`pnpm vitest run -c config/vitest.config.ts \
  apps/web/src/lib/services/training/__tests__/session-api-deadline.test.ts \
  apps/web/src/pages/api/training/sessions/__tests__/session.test.ts \
  apps/web/src/pages/api/training/sessions/__tests__/retry.test.ts \
  apps/web/src/pages/api/training/sessions/__tests__/messages.test.ts \
  apps/web/src/pages/api/training/sessions/__tests__/messages-idempotency.test.ts \
  apps/web/src/pages/api/training/sessions/__tests__/messages-deadline.test.ts \
  apps/web/src/pages/api/training/sessions/__tests__/list.test.ts`
over the session API deadline test and training session routes returned 7 files,
70 passed, 1 skipped.

The loopback-only telemetry canary (`COACH_TELEMETRY=1 bash
scripts/testing/run-coach-browser.sh` in a network namespace) passed after the
change: four malformed requests returned 400, only one message persisted, and
captured stdout/stderr, browser console, envelopes, envelope headers, item
events and CDP browser logs contained no synthetic transcript canary, session
UUID or credentials in hard-checked channels. A local CDP network log entry
contained the session URL; that channel is a local browser observation, not an
outbound envelope, and envelope/header channels reported transcript=false,
session=false, credentials=false, trace=false, replay=false.

`bash scripts/testing/run-coach-restore.sh` exited 0 on disposable PostgreSQL,
re-exercising invalid journals, traffic-gate admission controls, pre-deletion
restore, journal replay, participant erasure, unrelated-row preservation and
faculty reassignment. All disposable databases and dumps were removed. See
[evidence/privacy-local-2026-12-26.json](evidence/privacy-local-2026-12-26.json).
No deployed telemetry, production retention approval, backup/WAL coverage or
institutional privacy review is implied.
