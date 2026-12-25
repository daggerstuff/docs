# Supervised coaching rehearsal runbook

**Local rehearsal only.** Do not use production databases, real transcripts, or a public listener. Keep fixture credentials, tokens, and raw reviews out of Git and logs. A staging push can deploy production; this rehearsal requires no push.

## Browser acceptance

Use disposable PostgreSQL with the training schema and [rehearsal SQL](rehearsal.sql). Seed one fictional session, one persisted trainee turn, and an unrevoked, unexpired assignment scoped to the test release. The session must be synthetic and have a valid fictional profile. Map the identity provider subject to the trainee through `auth_accounts`; the fixture `/userinfo` response must carry the therapist permission. Use normal session validation, not E2E auth bypass. Bind the app and inference fixture to loopback. Use a trusted local test CA for the HTTPS identity fixture; do not disable certificate verification.

1. Start the app and measure time until it listens. Navigate to the real trainee session page without prewarming it and record the first navigation and first feedback request separately. A timeout counts as a failed attempt even if a retry succeeds.
2. Before generating, select **Load saved feedback** and expect no feedback. Select **Request feedback** and expect the persisted trainee turn ID in the response shown to the trainee.
3. Reload the page and select **Load saved feedback**. Expect the same citation, exactly one completed row in the current assignment scope, and no additional inference call for the load.
4. Clear the session cookie with the page still open. Selecting **Load saved feedback** must withhold the result. Check assigned faculty read-only access and unrelated-user denial separately; do not reuse the trainee cookie.
5. Stop fixture and app processes and remove only the disposable database and temporary credentials created for this run. Record failures, cold/warm timings, app revision, and whether identity and inference were fixture-backed. Do not retain raw tokens or transcripts in the release ledger.

From the repository root, run `bash scripts/testing/run-coach-browser.sh` with installed Node dependencies and Playwright Chromium (set `PLAYWRIGHT_BROWSERS_PATH` if installed in a custom location). Requires OpenSSL, local PostgreSQL on the standard Unix socket, and either `CREATEDB` or noninteractive `sudo -u postgres`. Ports 18732, 18734, and 18735 must be free. The script creates a fresh disposable database, seeds synthetic identities, and generates temporary TLS and fixture credentials; it tears them down after the browser checks. No retained fixture directory is needed.

Repeat with an authorized isolated Auth0 identity and the attested private coach before claiming an end-to-end release pass. The fixture run in [STATUS.md](STATUS.md) does not establish real login, pinned model behavior, or cold-start reliability.

## Stop and recovery

Do not expose the rehearsal outside loopback. If identity, release, or assignment cannot be verified, withhold feedback. If a rehearsal reveals unsafe output, stale data visibility, or a release mismatch, stop the coach process and verify that new feedback is unavailable while existing trainee messages remain readable to their owners. The process stop is a local procedure, not evidence of a production disable switch, rollback time, or data-integrity guarantee. Those require a separate rehearsal on the frozen release.

### Real Auth0 acceptance (not yet run)

Use a headed workstation and an authorized **non-production Auth0 tenant** with a dedicated app and loopback callback. Start the dev app on `127.0.0.1` with that tenant, disposable PostgreSQL, `E2E_TEST_AUTH=0`, and the isolated coach. Seed a fresh fictional assignment with no trainee messages or results; map three distinct tenant subjects to trainee, assigned faculty, and unrelated users. Do not reuse production credentials or export browser storage state.

Run `node scripts/testing/coach-auth0-acceptance.mjs http://127.0.0.1:PORT SESSION_UUID DISPOSABLE_DB`; complete the three sign-ins in the browser as prompted. The check exercises generation, reload, faculty read-only access, unrelated-user denial, and cookie-cleared denial. Record whether inference used a stub or the attested coach. Use a local `coach_browser_<digits>` database. The script submits a new synthetic message through the UI, checks its ID, text and trainee ownership via a separate PostgreSQL connection, and requires feedback to cite that exact ID before and after reload. Set `COACH_REHEARSAL_MESSAGE` to the exact approved synthetic trainee text for the pinned allowlist. The local fixture run uses a stub and does not prove model behavior.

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
starts unapproved and requires a decision against its own hashes. Interactive
use remains NO-GO regardless of the recorded-demo decision.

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

This checks the three ledger pins, the ZIP member bytes, and interactive NO-GO
without writing to the ledger or packet. It does not verify faculty authorship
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
