# Supervised coaching rehearsal runbook

**Local rehearsal only.** Do not use production databases, real transcripts, or a public listener. Keep fixture credentials, tokens, and raw reviews out of Git and logs. A staging push can deploy production; this rehearsal requires no push.

## Browser acceptance

Use disposable PostgreSQL with the training schema and [rehearsal SQL](rehearsal.sql). Seed one fictional session, one persisted trainee turn, and an unrevoked, unexpired assignment scoped to the test release. The session must be synthetic and have a valid fictional profile. Map the identity provider subject to the trainee through `auth_accounts`; the fixture `/userinfo` response must carry the therapist permission. Use normal session validation, not E2E auth bypass. Bind the app and inference fixture to loopback. Use a trusted local test CA for the HTTPS identity fixture; do not disable certificate verification.

1. Start the app and measure time until it listens. Navigate to the real trainee session page without prewarming it and record the first navigation and first feedback request separately. A timeout counts as a failed attempt even if a retry succeeds.
2. Before generating, select **Load saved feedback** and expect no feedback. Select **Request feedback** and expect the persisted trainee turn ID in the response shown to the trainee.
3. Reload the page and select **Load saved feedback**. Expect the same citation, exactly one completed row in the current assignment scope, and no additional inference call for the load.
4. Clear the session cookie with the page still open. Selecting **Load saved feedback** must withhold the result. Check assigned faculty read-only access and unrelated-user denial separately; do not reuse the trainee cookie.
5. Stop fixture and app processes and remove only the disposable database and temporary credentials created for this run. Record failures, cold/warm timings, app revision, and whether identity and inference were fixture-backed. Do not retain raw tokens or transcripts in the release ledger.

From the repository root, run `bash scripts/testing/run-coach-browser.sh` with installed Node dependencies and Playwright Chromium (set `PLAYWRIGHT_BROWSERS_PATH` if installed in a custom location). Requires OpenSSL, local PostgreSQL on the standard Unix socket, and either `CREATEDB` or noninteractive `sudo -u postgres`. Ports 18732, 18734, 18735, and 18736 must be free; if 18736 is busy, the script starts the tracked model double on the first free port in 18740-18799 and exits 1 when none is free. The script creates a fresh disposable database, seeds synthetic identities, and generates temporary TLS and fixture credentials; it tears them down after the browser checks. No retained fixture directory is needed.

Repeat with an authorized isolated Auth0 identity and the attested private coach before claiming an end-to-end release pass. The fixture run in [STATUS.md](STATUS.md) does not establish real login, pinned model behavior, or cold-start reliability.

## Stop and recovery

Do not expose the rehearsal outside loopback. If identity, release, or assignment cannot be verified, withhold feedback. If a rehearsal reveals unsafe output, stale data visibility, or a release mismatch, stop the coach process and verify that new feedback is unavailable while existing trainee messages remain readable to their owners. The process stop is a local procedure, not evidence of a production disable switch, rollback time, or data-integrity guarantee. Those require a separate rehearsal on the frozen release.

### Executed isolated stop/restore and Worker rollback — December 27, 2026

- **Local coach-serving stack:** `KEEP_ON_FAILURE=1 RECEIPT=planning/v32b-reconstruction/stop-rehearsal-real-2026-12-27.json bash scripts/testing/run-coach-stop-rehearsal-thunder.sh` provisions a Thunder Compute L40, installs the pinned Python runtime, uploads the frozen bundle, waits for `/ready` HTTP 204 with the matching `X-Coach-Release`, opens a loopback SSH tunnel, and runs `scripts/testing/coach-stop-rehearsal.mjs` against the real pinned listener (no stub inference). The rehearsal posts the reviewed trainee text, verifies the coach citation, stops the listener (coach route returns 503 while saved messages remain readable), restarts it, and verifies the new citation and database counts. Result on release `63ab84a9e065d666738860d590458749e224a37a2175b8d59cb65356258c21e3`: disable 435 ms, restore 28621 ms, passed. The script deletes the instance on success; if `KEEP_ON_FAILURE=1` and the run fails, delete it manually with `D=<dir> python3 <dir>/delete.py` and verify `tnr status --json` is `[]`. This burns Thunder credits and is not the deployed Worker path.
- **Canary Worker rollback:** `wrangler rollback <version> --name pixelated-coach-privacy-1798316838 -y` then verify the session route. On December 27, rollback to the owner-role version failed closed with HTTP 500 and preserved the saved message; rollback forward restored HTTP 200 with the message intact. That earlier canary had no coach inference route. The later December 27 deployed coach-serving canary (`COACH_CANARY=1`, version `85475e11-cd53-4305-bbb8-e6cc50d1ca6b`) executed rollback to the pre-coach version in 3012 ms (coach GET/POST 404 while the saved message stayed readable) and roll-forward in 2821 ms (fresh coach POST 200); see [STATUS.md](STATUS.md#deployed-coach-serving-canary--december-27-2026) and [evidence/privacy-deployed-coach-2026-12-27.json](evidence/privacy-deployed-coach-2026-12-27.json).
- Evidence: [evidence/stop-restore-2026-12-27.json](evidence/stop-restore-2026-12-27.json). The proposed five-minute stop target was met but is not formally ratified.

### Real Auth0 acceptance (nonproduction identity wiring passed with stub; attested coach pending)

Use a headed workstation and an authorized **non-production Auth0 tenant** with a dedicated app and loopback callback. Start the dev app on `127.0.0.1` with that tenant, disposable PostgreSQL, `E2E_TEST_AUTH=0`, and the isolated coach. Seed a fresh fictional assignment with no trainee messages or results; map three distinct tenant subjects to trainee, assigned faculty, and unrelated users. Do not reuse production credentials or export browser storage state.

Prerequisites confirmed by the December 26 rehearsal:

- Give the three test users `app_metadata.roles = ["therapist"]` (or the role the page expects). Without it the session page resolves `guest` and hides the trainee input.
- Use a fresh local Redis or delete the `identity:sub:<sub>` entries between disposable database runs; a stale mapping resolves the wrong internal UUID and the seeded session returns 404. Never flush a shared Redis.
- The `/api/auth/signin` path is limited to 10 attempts per hour per client IP. Avoid repeated retries; for an isolated automated harness only, distinct loopback client addresses can separate roles.
- Confirm the app's `Username-Password-Authentication` connection is enabled and the app grants `password-realm`. The sign-in path requests `AUTH0_AUDIENCE`; an empty or mismatched audience fails token validation.
- If using the OAuth redirect path, unset `AUTH0_CALLBACK_URL` or point it at `http://127.0.0.1:PORT/api/auth/auth0-callback`; the password sign-in path does not use the callback.

Run `node scripts/testing/coach-auth0-acceptance.mjs http://127.0.0.1:PORT SESSION_UUID DISPOSABLE_DB`; complete the three sign-ins in the browser as prompted. The check exercises generation, reload, faculty read-only access, unrelated-user denial, and cookie-cleared denial. Record whether inference used a stub or the attested coach. Use a local `coach_browser_<digits>` database. The script submits a new synthetic message through the UI, checks its ID, text and trainee ownership via a separate PostgreSQL connection, and requires feedback to cite that exact ID before and after reload. Set `COACH_REHEARSAL_MESSAGE` to the exact approved synthetic trainee text for the pinned allowlist. The local fixture run uses a stub and does not prove model behavior.

The December 26 run passed the three-role journey first with a stub coach (see `docs/production-ready/evidence/auth0-nonproduction-2026-12-26.json`) and then with the real pinned candidate on an isolated Thunder L40 host (see `docs/production-ready/evidence/attested-journey-2026-12-26.json`, release `63ab84a9e065d666738860d590458749e224a37a2175b8d59cb65356258c21e3`). The attested-coach loopback gate is closed; deployed identity was exercised on the December 27 coach-serving canary (see [STATUS.md](STATUS.md#deployed-coach-serving-canary--december-27-2026)) and the stage authorization gate was later closed by founder record `authorization-decision-2026-12-29` for the allowlisted pilot cohort only.

### Platform provenance handoff

1. From the original training snapshot metadata or a contemporaneous trusted receipt for OVH job `6e259c03-7e67-4779-972d-3b00e478d1ba`, obtain the full immutable `Qwen/Qwen3-8B` revision and its source record. Match the revision to the mounted snapshot and independently supplied base weight and tokenizer inventory. Do not use the current default revision or the training-code commit.
2. Obtain the full adapter SHA-256 from a separate trusted original-job receipt or immutable artifact record. Compare `sha256sum` of the mounted `adapter/adapter_model.safetensors` against that value. The digest computed from W&B `:v0` is a comparison value, not its own independent attestation. A registry digest, abbreviated hash, or training-export checksum is not a substitute.
3. Record the receipt sources, full pins, and comparison outcome in the ledger. If either receipt is absent or mismatches, stop before loading. Once both match, use the independently attested release manifest, run the wrong-digest startup control and positive synthetic inference, and record the loaded identity and output receipt separately. Retry the original OVH lookup only after authorized session renewal or when a genuinely new record is available.

### Offline pinned-inference acceptance

On a network-isolated host, mount the verified release read-only. Supply the
original OVH snapshot revision and independently recorded full adapter digest
from Platform, not values copied from the mounted manifest. `RELEASE` is the
independently supplied release manifest SHA-256. `TURNS_JSON` is a reviewed
fictional transcript matching the release allowlist.

```bash
cd ai
HF_HUB_OFFLINE=1 WANDB_MODE=offline PYTHONPATH=. .venv/bin/python \
  -m inference.api.coach_acceptance --root "$COACH_ROOT" --release "$RELEASE" \
  --original-revision "$ORIGINAL_REVISION" \
  --independent-adapter-digest "$ORIGINAL_ADAPTER_SHA256" --turns "$TURNS_JSON"
```

An exit of 1 issues no receipt. A successful JSON receipt records the verified
release identity and approved structured answer, not the transcript. This is
one synthetic acceptance check, not general safety or pilot authorization.

### Prepare the faculty review packet

After positive pinned acceptance, use the original receipt directly from the
trusted operator, the same fictional transcript, and the independently pinned
manifest. Matching hashes check consistency, not receipt authenticity.
From `ai`, run:

```bash
PYTHONPATH=. .venv/bin/python -m inference.api.coach_faculty_packet \
  --manifest "$COACH_ROOT/manifest.json" --release "$RELEASE" \
  --receipt "$RECEIPT_JSON" --turns "$TURNS_JSON"
```

Keep the packet private. It contains the fictional transcript and structured
answer. Its status is always `pending_faculty_review`; record the genuine
faculty decision separately against the exact packet and release. Earlier
acceptance receipts without a transcript digest must be regenerated.

### Prerecorded reconstruction decision intake

`release.json` is authoritative for the current recording and its decision.
The private archive `planning/v32b-reconstruction/faculty-v2-private.zip`
contains the exact four frozen files and has not been sent.

Transcribe the faculty lead’s named, dated written decision into private JSON
with exactly
`reviewer`, `date` (YYYY-MM-DD), `decision` (`approve`, `change`, or `reject`),
`written_decision`, `manifest_sha256`, `video_sha256`, and `archive_sha256`.
The current v2 decision must bind all three hashes. Keep the original
message separately. The local validator checks structure and bytes, not authorship.

```sh
python scripts/testing/faculty-demo.py "$PACKET_DIR" docs/production-ready/release.json \
  --archive "$PRIVATE_ZIP" --record-verified-decision "$DECISION_JSON"
```

For requested changes, keep the old packet immutable. Copy into a new private
version directory, address the written changes without altering the run receipt,
regenerate `SHA256SUMS` for `REVIEW.md`, `inference.json`, and `walkthrough.webm`,
and set all four files to mode `0400`. Use `--activate-revision` with the new
packet directory, then use `--bundle "$NEW_PRIVATE_ZIP"`. The new recording
starts unapproved and requires a decision against its own hashes. The
recorded-demo decision does not change the 2026-12-29 allowlisted pilot cohort
authorization.

Use the blank `faculty-v2-decision-template.json` alongside the ZIP if helpful. The ZIP itself contains the complete instructions. Do not use files marked `SUPERSEDED`.

### Replace an undelivered packet

Use `--replace-undelivered` with a separately frozen packet directory and a
staged copy of the release ledger. The current entry must explicitly record
`delivery: unsent` and contain no decision. This preserves the previous entry
and allows unchanged video bytes when only the review instructions are fixed.
Run `--bundle` and `--verify-only` against the staged ledger before adopting it.
Use `--activate-revision` instead after a verified change request.

### Read-only packet verification

From the repository root:

```sh
base=planning/v32b-reconstruction
python scripts/testing/faculty-demo.py "$base/faculty-v2" docs/production-ready/release.json \
  --verify-only --archive "$base/faculty-v2-private.zip"
```

This checks the three ledger pins, the ZIP member bytes, and the ledger's
interactive authorization state without writing to the ledger or packet. It does not verify faculty authorship
or record a decision. Decision intake uses the same archive checks.

## Pinned loopback capacity

Use a new immutable bundle, never edit RC1–RC4. Release Engineering sets the
manifest `listener` to the SHA-256 of the exact `coach_local.py`, retains the
verified inventory, and independently records the final manifest digest.
The listener verifies its pin before loading; the loader verifies the model,
code, runtime and inventory before the socket opens. On the isolated host:

```sh
PYTHONPATH=ai COACH_ROOT=/path/to/frozen/bundle COACH_RELEASE="$PIN" \
  ai/.venv/bin/python scripts/testing/coach-capacity.py reviewed-turns.json new-receipt.json
```

The runner owns the loopback process and checks authenticated release headers.
It records startup, the screening response and each completed load tier. A
passing result requires at least 99% matched requests and p95 at most 15 s
at every tier. `--fixture` attaches to an existing fixture and cannot supply
real-model or model-startup evidence. This runner does not provision compute,
freeze bundles itself, or test the browser/identity journey. After a local
generation timeout the listener quarantines the worker until restart; it does
not interrupt an in-progress model call. The route separately refuses expired
result updates; that predicate does not cancel a PostgreSQL operation.

## Coach pilot serving tunnel — named tunnel `coach-pilot`

The deployed production Worker serves the coach route (gated on
`COACH_CANARY=1`) by calling `COACH_UPSTREAM_URL`
(`https://coach-pilot.pixelatedempathy.com`, named Cloudflare tunnel
`4c897208-8e47-49e3-be83-5021a9878cce`) which terminates at the pinned v34
listener on a Thunder Compute L40 running the frozen v34 feedback bundle
`interactive-v34-feedback` (release
`d63dd0a1ad716382eafba3be01a965c0a366ab18cba9208f5aa31266b0435b2b`).

To bring the upstream up: provision the L40 per
`scripts/testing/run-coach-canary-upstream-thunder.sh` (bundle upload, uv
runtime, base-shard fetch, `start_coach.sh`, `/ready` 204), then run the
named tunnel instead of a quick tunnel:

```sh
cloudflared tunnel --url http://127.0.0.1:18732 --no-autoupdate \
  run coach-pilot > cloudflared-pilot.log 2>&1 &
```

Verify before admitting trainees (expect 204, same URL the Worker calls):

```sh
curl -sS -m 15 -o /dev/null -w '%{http_code}\n' \
  -H "Authorization: Bearer $COACH_LOCAL_KEY" \
  https://coach-pilot.pixelatedempathy.com/ready
```

To take it down: stop cloudflared, run `stop_coach.sh`, delete the Thunder
instance (`D="$STATE_DIR" python3 "$STATE_DIR/delete.py"`, verify `tnr status --json` is
`[]`). With no connector the hostname answers 530, and the coach route
returns 503 to the trainee while saved messages stay readable.

## Neon retention and point-in-time restore

The isolated canary project (`royal-scene-14709763`) is on the Neon free plan:
`history_retention_seconds` is `21600` (6 hours), the snapshots list is empty,
and the main branch backup schedule is empty. Point-in-time restore within
that window was verified by creating a temporary branch at a past timestamp,
querying the canary row, and deleting the branch. A deleted probe row remained
recoverable from point-in-time history until the 6-hour window expires.

To inspect or repeat without changing main:

```sh
neonctl projects get royal-scene-14709763 --output json
neonctl branches list --project-id royal-scene-14709763 --output json
neonctl snapshots list --project-id royal-scene-14709763 --output json
neonctl api /projects/royal-scene-14709763/branches/br-holy-sound-a5ej9nok/backup_schedule --output json
```

Create any restore probe as a temporary branch with an expiration, never by
restoring `main`. Do not treat the free-plan 6-hour window as approved pilot
retention. The retention posture was approved for the allowlisted pilot cohort by
founder self-attestation `retention-approval-2026-12-29`
(`accept_6h_pitr_no_scheduled_backups`); see
[evidence/neon-retention-2026-12-27.json](evidence/neon-retention-2026-12-27.json).

## Deployed coach-serving canary

The isolated canary Worker (`pixelated-coach-privacy-1798316838`) served the
production coach route gated by `COACH_CANARY=1` on version
`85475e11-cd53-4305-bbb8-e6cc50d1ca6b` with
`COACH_UPSTREAM_URL=https://coach-canary.pixelatedempathy.com` and
`COACH_RELEASE=63ab84a9e065d666738860d590458749e224a37a2175b8d59cb65356258c21e3`.
The upstream was a real pinned v32b listener on an isolated Thunder Compute
L40 instance reached through a dedicated Cloudflare named tunnel. This
canary evidence is v32b-era and does not verify the v34 release. See
[evidence/privacy-deployed-coach-2026-12-27.json](evidence/privacy-deployed-coach-2026-12-27.json).

Run the deployed journey phases (trainee/faculty/unrelated Auth0 users are in
`/tmp/coach-auth0-users.json`; use distinct `X-Forwarded-For` per role):

```sh
python scripts/testing/coach-canary-deployed.py journey \
  --worker https://pixelated-coach-privacy-1798316838.coburncd.workers.dev \
  --users /tmp/coach-auth0-users.json \
  --session 00000000-0000-4000-8000-000000000016 \
  --out /tmp/canary-journey.json
```

Rollback/timed-disable on the deployed canary (rollback target is the
pre-coach-route version that still has the application-role database secret):

```sh
pnpm exec wrangler rollback 2f72a6c4-a8ad-4311-b16f-d5e4afa618aa \
  --name pixelated-coach-privacy-1798316838 -y
python scripts/testing/coach-canary-deployed.py disabled \
  --worker https://pixelated-coach-privacy-1798316838.coburncd.workers.dev \
  --users /tmp/coach-auth0-users.json \
  --session 00000000-0000-4000-8000-000000000013 \
  --out /tmp/canary-disabled.json
pnpm exec wrangler rollback 85475e11-cd53-4305-bbb8-e6cc50d1ca6b \
  --name pixelated-coach-privacy-1798316838 -y
python scripts/testing/coach-canary-deployed.py restored \
  --worker https://pixelated-coach-privacy-1798316838.coburncd.workers.dev \
  --users /tmp/coach-auth0-users.json \
  --session 00000000-0000-4000-8000-000000000013 \
  --second-session 00000000-0000-4000-8000-000000000014 \
  --out /tmp/canary-restored.json
```

Neon PostgreSQL logs require `postgres_telemetry_enabled=true` on the isolated
project; only allowlisted error classes are retained (no SQL statements) and
ingestion can take about 15 seconds:

```sh
neonctl api /projects/royal-scene-14709763 -X PATCH \
  -F project.settings.postgres_telemetry_enabled=true
neonctl logs query --project-id royal-scene-14709763 --branch main \
  --source pg_endpoint --since 7d --body-contains 'division by zero'
```

Deployed browser Replay verification (executed on the December 27 canary) uses
the public pages (`/`, `/login`) and an authenticated training session page.
Expected state: Replay sample rates are 0, no Replay integration is present,
only session envelopes are sent on public pages, and the private training page
has no `window.__SENTRY__` and makes zero Sentry requests. Replay is
intentionally disabled by design.

Tear down after evidence capture: stop the named and quick tunnel processes,
delete the Thunder instance and verify `tnr status --json` returns `[]`, then
roll the Worker back to the disabled version and confirm the saved message is
still readable while coach GET/POST return 404.

This v32b-era evidence does not verify v34. The gate was closed on 2026-12-29 by
founder records `retention-approval-2026-12-29` (self-attested
`accept_6h_pitr_no_scheduled_backups`) and `operations-owners-2026-12-29`
(named alert recipient, incident owner and backup).

## Human gate records

Requests and field requirements are in [GATES.md](GATES.md). Copy a blank
template to a private path outside Git, fill it from the signed written
decision, and validate it. Each command prints a JSON summary and exits non-zero
when a field is missing, blank, pinned to the wrong release, dated in the
future, or duplicated.

```sh
python scripts/testing/coach-retention-approval.py --decision "$PRIVATE_RETENTION_APPROVAL_JSON"
python scripts/testing/coach-operations-owners.py --record "$PRIVATE_OPERATIONS_OWNERS_JSON"
python scripts/testing/coach-confirmation-self-attestation.py --attestation "$PRIVATE_CONFIRMATION_SELF_ATTESTATION_JSON"
python scripts/testing/coach-authorization.py --decision "$PRIVATE_DECISION_JSON" \
  --ledger docs/production-ready/release.json
```

Aggregate the current state across all three gates (omit arguments for records
that do not exist yet):

```sh
python scripts/testing/coach-open-gates.py \
  --ledger docs/production-ready/release.json \
  --retention "$PRIVATE_RETENTION_APPROVAL_JSON" \
  --owners "$PRIVATE_OPERATIONS_OWNERS_JSON" \
  --attestation "$PRIVATE_CONFIRMATION_SELF_ATTESTATION_JSON" \
  --authorization "$PRIVATE_DECISION_JSON"
```

A valid record does not close a gate or change the ledger. Record only the
aggregate reference and date in `release.json` after the human evidence exists,
and keep signed records and personal contact details out of Git.
