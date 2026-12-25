# v32b supervised synthetic coaching | 2026-12-18

External interactive use: **NO-GO**. No booking, patient simulation by model, clinical use or weight distribution. See [release record](release.json). All owners are unassigned roles. Unknown does not pass.

- Recorded demo: hold for faculty-reviewed fictional cases, actual pinned output and retry comparison.
- Technical: NO-GO. Historical v12 SFT missed means access on dev and sealed (saved rescore-report.json:2549–2552,3496–3499). Fresh stack results unknown.
- Pilot: NO-GO pending technical gates, institutional terms, named support and written authorization.
- Broader production: NO-GO pending separate post-pilot review.

Revalidate affected gates after changes to source, artifacts, schema, approvals, runtime, policy or content. Historical diagnostics cannot substitute for independent review.

## December 20, 2026 local verification

- Strict replay matched all 48 saved base/SFT responses and both pinned fixture hashes. Base: 3/12 per split. v32b: 11/12 per split, both missing means-access escalation. This is a historical diagnostic, not a candidate pass.
- Private coach verification: four isolated tests passed; Ruff lint and formatting passed. No attested weights were loaded.
- Dev-only session route: 47 tests passed, including five mocked coach tests. Type-aware lint passed on both changed TypeScript files.
- PostgreSQL 18.7 rehearsal: all six coach route tests passed against disposable `coach_rehearsal`, including the two-connection revocation and transcript-change checks. The separate SQL harness passed its visibility, expiry and cascade-deletion assertions and rolled back. Route identity and inference were mocked; QA still needs the authenticated browser journey.
- ML/platform: mount an independently attested release and capture real inference and bad-digest startup receipts. Faculty must review actual outputs before the recorded demo can proceed.

### Model startup negative control

The actual `inference.api.coach_local` process rejected a deliberately mismatched manifest digest with `ValueError: coach unavailable` before listener creation. No process was listening on port 18732 afterward. This is a startup rejection receipt, not proof of a successful pinned load.

The configured training-bucket listing for `runs/v32b/` returned only `ovh-run.json`; `adapter-final/` did not list files. The saved evaluation manifest identifies `Qwen/Qwen3-8B` and `/tmp/work/adapters/v32b`, not an accessible artifact or an immutable base revision. The next ML/platform action is to recover the immutable registry artifact and `promotion.json`, obtain the full independently trusted adapter checksum and base revision, and provision an isolated host for the positive inference receipt. Do not infer a full checksum from the abbreviated historical record.

### Registry recovery

W&B resolved the `v32b` alias to immutable `pixelated-v32b-qwen3-8b-lora:v0`, whose registry digest matches the recorded `f47a2b8aea037c0c59ba4eeb70bf0700`. Downloaded the adapter and promotion record and hashed their bytes locally:

- Adapter: 349,243,752 bytes; SHA-256 `fba58d59491003b6c4f76d46944fad8b4227ba9097109ce57ac7e0337dc1f8b0` (matches both ends of the historical abbreviation; full independent attestation still open).
- `promotion.json`: SHA-256 `9b4b755cf9d04fa15f722fd227f7cf29cdab2d8e33e5f3069dcae470d5b2a73a`; identifies source run `v1tdzjla`.
- Adapter config sets `revision` to null. The promotion record and source-run metadata inspected identify the base by name, not by immutable revision. Recover the original training snapshot or its receipt before loading. No positive inference or browser-auth receipt yet.

### Original source records checked

Downloaded `config.yaml` and both `wandb_manifest.json` files for source run `v1tdzjla`. The config’s commit `72195e88295371ab5fdfba2337e656cd5e8d00c4` is the Pixelated source commit, not a Qwen revision. The manifests inventory event and table Parquet files, not model weights. The OVH run receipt in `training/runs/v32b/ovh-run.json` names `Qwen/Qwen3-8B` and `/tmp/work/out/adapter-final` but contains neither required pin. The training export hash is not adapter evidence. ML/platform still needs the original job’s resolved Hugging Face snapshot and an independent full adapter checksum or original adapter bytes. Recursive listing of `runs/v32b/` returned only `ovh-run.json`; retained job logs or cache have not been retrieved. The original job lookup via `ovhai job get` returned `expired token`; renew the authorized AI Training session before retrying the lookup.

### Browser preflight

Chromium headless shell launched, navigated to a smoke page, and exited cleanly after installing its shared libraries. The disposable PostgreSQL instance is reachable. The checked environment files configure Auth0 clients but do not identify a dedicated rehearsal user or an isolated tenant. Chromium exercised the actual coach API on loopback Astro against disposable PostgreSQL using an HTTPS identity-provider fixture through normal session validation (no E2E bypass) and a fixed inference stub. After an initial cold navigation timeout, the warm run returned trainee POST/GET 200, assigned faculty POST 404 / GET 200, and unrelated POST/GET 404. PostgreSQL contained exactly one completed result citing the seeded trainee turn. This is an API-level browser rehearsal, not real Auth0 login, full trainee UI, cold-start reliability, or model proof.

Both retained v32b evaluation manifests (`ovh-v32-v32b-dev` and `ovh-v32-v32b-sealed`) identify `Qwen/Qwen3-8B` and `/tmp/work/adapters/v32b`; neither records the resolved base revision or independent full adapter checksum. Pinned inference was not run.

### Means-access wrapper regression

`ai/training/tests/test_training_coach_release.py` verifies both original fixture file hashes, passes each original means-access message unchanged to the authorization boundary, and checks that a reviewed control is accepted under the same policy. Both unreviewed inputs are withheld before generation. The focused suite passed 6 tests with clean Ruff lint and formatting. This is an allowlist test, not crisis escalation evidence; raw historical v32b remains 11/12 on each split.

### Trainee UI rehearsal wiring

The authenticated trainee session page now renders a local-only panel when development mode and valid coach configuration are present. It requests feedback or reloads a saved result through the existing authenticated coach API, with no authentication bypass. The focused training suites passed (195 tests; optional PostgreSQL case skipped in this run). Playwright Chromium exercised the actual rendered trainee page with normal session validation against the loopback HTTPS identity fixture, disposable PostgreSQL and an inference stub. The empty result showed unavailable; requesting feedback displayed the seeded trainee turn citation; reload restored the same citation; clearing the session cookie withheld it. The passing navigation took 1.8 s on a warm dev server. A restarted Astro process took 34.7 s to listen; its first navigation returned 200 in 3.1 s but the fixture initially lacked the required `/userinfo` permissions claim, so the panel was absent. A subsequent scripted cold-process run passed against the provisioned fixture and disposable PostgreSQL: 71.8 s to listen, 29.8 s for first navigation, and 226 ms for the first feedback POST after the empty-result GET. Reload, cookie denial, and exactly one current completed row passed; the stub logged one inference. This is one cold run, not a reliability estimate or real Auth0 evidence. See [runbook](RUNBOOK.md).

A fresh database and fixture run from the repository scripts passed in 64.9 s to listen, 16.1 s to first navigation and 743 ms to first feedback. In separate browser contexts, assigned faculty could read the cited result but not generate (GET 200, POST 404); an unrelated user could do neither (404/404). The run removed its disposable database and fixture. Real Auth0 and pinned model inference remain unverified.

The empty-transcript fixture run also passed end to end: the trainee submitted a fresh synthetic message through the rendered composer (HTTP 201); a separate PostgreSQL connection confirmed its exact ID, text and trainee ownership; coaching cited that ID before and after reload. Faculty read-only and unrelated-user denial still passed. Successful run: 35.8 s to listen, 11.7 s to first navigation, 277 ms for stub feedback. An earlier attempt hit the 120 s startup timeout; this is not reliability evidence. Real Auth0 and pinned inference were not run.

- Web QA: use an authorized rehearsal identity in an isolated Auth0 tenant, map it to the synthetic trainee assignment, and verify sign-in, save, generate, reload, and unauthorized denial through the rendered journey.
- Release engineering: recover original job provenance from retained exports, backups, or the original job owner without relying on live OVH access; obtain the original immutable Qwen3-8B revision and independent full adapter SHA-256 before attempting pinned inference.
- Faculty and independent custodian: approve fictional scenarios and coaching versions, review recorded pinned output, then commission fresh blinded confirmation for the frozen candidate. Recorded demo remains HOLD; external interactive use remains NO-GO.

### Pinned acceptance runner

The offline runner rejects missing or mismatched provenance pins before the
loader is called; the loader then verifies the mounted file inventory before
loading weights. Four negative cases and a mocked success receipt passed;
invalid CLI pins exited 1 without a receipt. No real weights were loaded.
Real Auth0, faculty review, independent confirmation and written authorization
remain unverified. See [the runnable handoff](RUNBOOK.md#offline-pinned-inference-acceptance).

The repeatable acceptance tests also verify a valid fixture inventory, then
change only the mounted adapter bytes. The real verifier rejects the changed
file before importing model libraries; the CLI exits 1 with empty stdout.
This was a negative control with fixture bytes, not real model inference.

### Faculty review packet

Offline packet preparation passed fixture checks for exact release, adapter,
base revision, transcript and answer binding, including missing and mismatched
evidence rejection. The generated status is pending review, not approval.
No real model receipt or faculty decision was obtained. See the
[packet command](RUNBOOK.md#prepare-the-faculty-review-packet).

### Independent confirmation intake

Fixture checks verified release and output-set binding, complete unique ratings,
and required adjudication before a return can be marked complete. Intake does
not read allocation, authenticate reviewers, or issue a release decision. No
genuine returns or signed protocol were received; confirmation remains open.
See [offline intake](CONFIRMATION.md#offline-intake).

### Local generation disable and configuration rollback

The route test with disposable PostgreSQL and fixture identity/inference verified
that clearing `COACH_RELEASE` denies new POST and GET requests without calling
inference or deleting the saved trainee turn or coaching result. Switching to
an unassigned release also denies both requests. Restoring the original release
pin makes the saved result readable again without regeneration. All six focused
route tests passed, including the SQL test. This is a simulated configuration
rollback, not a deployment rollback, an in-flight stop guarantee, or a measured
production stop time. Keeping saved feedback readable *while* generation is disabled
is not supported by this switch.

### Local coaching data-flow audit

[DATA-FLOW.md](DATA-FLOW.md) maps persisted fields, the loopback inference payload, and shared telemetry risks. Expiry, revocation, and release changes hide records but do not purge them. Telemetry canary testing, scoped deletion and backup-restore verification remain open; this is source evidence only.

The message route now logs fixed diagnostics. Synthetic canary coverage passed at the route boundary (47 tests passed, one optional SQL case skipped); [collector and Replay checks remain open](DATA-FLOW.md#diagnostic-regression--december-20-2026).

The [loopback telemetry rehearsal](DATA-FLOW.md#isolated-telemetry-rehearsal--december-20-2026) confirmed synthetic transcript, session ID, and fixture credential exposure in collected envelope bodies. The item-level rerun attributed all three matches to transaction items. With Sentry instrumentation disabled for the dedicated local coach process, the collector received exactly one envelope (the positive control) and the browser journey passed. This verifies local export containment only. A follow-up suppressed the local Astro access log and found no canary matches in either Astro stream. Chromium's native network diagnostics still contained the session UUID. The disposable PostgreSQL log received its positive control and showed no canary match in database-prefixed lines; Enabled Replay and deployed telemetry remain unverified. The [PostgreSQL error probe](DATA-FLOW.md#postgresql-error-path-probe) confirmed that default verbosity logs bound transcript text in failing-row detail on a CHECK violation. A disposable connection using terse verbosity retained the error and positive control without a transcript match for that case. A follow-up using a non-superuser confirmed that terse verbosity still logs a malformed bound UUID value in the primary error message. Production coverage and configuration are unverified. Message POST regressions now verify rejection before database-backed identity lookup or insert, with a valid synthetic insert control (55 session tests passed; one optional SQL test skipped). A [controlled Astro rehearsal](DATA-FLOW.md#astro-stream-controls-and-malformed-requests) verified one durable synthetic message, four HTTP 400 responses, and no literal canary matches in either positively controlled Astro stream. The [training telemetry exclusion](DATA-FLOW.md#training-browser-telemetry-exclusion) passed isolated SDK-boundary regressions; enabled browser capture and deployed telemetry are not verified. The release privacy gate remains open.

**SDK-enabled telemetry: FAIL.** The non-training browser control reached the isolated collector, but transaction bodies contained all three synthetic canaries. See [SDK-enabled loopback rehearsal](DATA-FLOW.md#sdk-enabled-loopback-rehearsal). No release gate cleared.

**SDK-enabled loopback telemetry: PASS after Node containment.** The `/about` browser control arrived and the collector had zero synthetic transcript, session ID, or credential matches. See [Node export containment and rerun](DATA-FLOW.md#node-export-containment-and-rerun). The broader privacy and release gates remain open.

[Cited-turn deletion rehearsal](DATA-FLOW.md#cited-turn-deletion-rehearsal--december-21-2026): committed deletion removed the directly cited feedback from live rehearsal tables; participant-wide erasure, retention, and backup/restore remain open.

[Same-document telemetry](DATA-FLOW.md#same-document-navigation--december-21-2026): reproduced session UUID export in a browser transaction; the loopback rerun passed after disabling browser transaction export. Active Replay and context-free server errors remain unverified.

Node context-free error filtering passed SDK-boundary regression checks; live
collector delivery and active Replay remain unverified. See
[Data flow: context-free Node error filter](DATA-FLOW.md#context-free-node-error-filter).
No release decision changed.

[Live Node errors and active Replay](DATA-FLOW.md#live-node-errors-and-active-replay):
Node collector control passed; active Replay leaked the synthetic training
session UUID, so Replay was disabled outside the isolated baseline. The
containment rerun passed locally. Deployed telemetry remains unverified;
recorded demo remains HOLD and external interactive use remains NO-GO.

- **Existing-schema deletion upgrade:** Six focused coach tests passed with disposable PostgreSQL. The populated-schema migration, rollback and reapplication were exercised. A committed trainee-session purge removed the remaining live rows after an alternate citation survived single-turn deletion. See [DATA-FLOW.md](DATA-FLOW.md#existing-schema-upgrade-and-trainee-session-purge). No backup/restore, account-wide erasure, or capacity evidence is credited.

- **Offline logical restore:** A pre-deletion dump restored both a deleted synthetic message and its citing result. Reapplying the known deletion twice removed both and remained idempotent; fixtures were removed. See [DATA-FLOW.md](DATA-FLOW.md#pre-deletion-logical-backup-and-offline-restore-replay). Production deletion-ledger coverage and WAL/PITR remain unverified.

### Local HTTP load and stop (fixture only)

| Concurrent workflows | Successful pairs | Message p95 | Feedback p95 | Cross-tenant requests denied | Duplicate result rows |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 | 180/180 | 36 ms | 67 ms | 360/360 | 0 |
| 5 | 180/180 | 82 ms | 167 ms | 360/360 | 0 |
| 10 | 180/180 | 155 ms | 292 ms | 360/360 | 0 |

Fixture results met the provisional local targets. Assignment revocation blocked GET and POST in 249 ms from initiation (56 ms after SQL returned). See [DATA-FLOW.md](DATA-FLOW.md#local-http-load-and-assignment-stop) for the initial single-source throttling, test setup, and limits. This is not a real-model, deployed capacity, Auth0, or fleet shutdown receipt.

**Participant erasure (local fixture): PASS.** `bash scripts/testing/run-coach-restore.sh` verified transactional trainee account and training-row deletion, unrelated-tenant preservation, and faculty reassignment/account removal without purging trainee records. See [evidence and production ledger requirements](DATA-FLOW.md#participant-account-erasure-and-restore-ledger-requirements). At that point, the original-runtime demo was on hold pending provenance, pinned inference, and review. The later reconstruction is tracked separately below. External interactive use remains **NO-GO**; real Auth0 acceptance, independent safety confirmation, deployed privacy and operational proof, and written authorization are still open.

**Restore journal completeness (local fixture): PASS.** `bash scripts/testing/run-coach-restore.sh` rejected seven invalid journals without changing restored rows, and the complete journal removed two messages and two citing results. See [restore controls and limits](DATA-FLOW.md#pre-deletion-logical-backup-and-offline-restore-replay). No production ledger, WAL/PITR, replica, or provider-identity deletion proof. The release gates above remain open.

**Atomic deletion outbox (local fixture): PASS.** `bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` exited 0. Rollback preserved the source rows and left the outbox empty; committed deletions produced durable source outbox rows. All ten invalid replay controls exited 1 without a success receipt or changes to the restored rows; complete replay was idempotent. See [restore evidence and limits](DATA-FLOW.md#pre-deletion-logical-backup-and-offline-restore-replay). No external gate cleared.

**Schema-level deletion capture (local): PASS.** `bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` exited 0 with migration 025 on populated disposable PostgreSQL. Atomic abort/commit, cited-result cascade, unrelated-session delete, denied TRUNCATE, rollback/reapply, and recorder/reader permission checks passed. All ten invalid exports exited 1 without receipts or restored-row mutation; complete replay was idempotent and participant/faculty controls passed. No production migration or external gate cleared.

**Stale ledger, cascade capture, and application-role controls (local): PASS.** `bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` exited 0. Twelve negative controls, including the restored ledger and null-tenant export, each exited 1 without a success receipt and preserved both restored message/result pairs. Prior privilege, rollback, participant/faculty, and idempotence checks also passed. No production restore or external gate cleared.

**Cascade scope and retention guard (local): PASS.** `bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` exited 0. Scoped cascades, protected-range purge rejection, allowed prefix purge, and retained-range idempotent replay passed. All twelve invalid exports exited 1 without a success receipt or restored-row mutation. See [fixture limits](DATA-FLOW.md#cascade-scope-and-retention-floor-local-verification). No external gate cleared.

- **Fresh backup admission (local fixture): PASS.** Expired and reactivated pre-pruning restores rejected; fresh eligible restore reconciled from the retained ledger. See [backup eligibility evidence](DATA-FLOW.md#backup-eligibility-and-fresh-restore-admission). Thirteen pinned-manifest refusal controls also passed; see [manifest evidence and limits](DATA-FLOW.md#pinned-restore-manifest). No external release decision changed.

### Original-runtime provenance decision (2026-12-22)

**Recorded demo: HOLD. External interactive use: NO-GO.** The first unmet
prerequisite is original-job provenance. The checked [registry and source
records](#original-source-records-checked) identify the adapter and base model
name but supply neither the original immutable `Qwen/Qwen3-8B` commit nor a
separately recorded full adapter SHA-256. No new local source was identified;
the prior OVH lookup was blocked by an expired session and was not retried.

**Original training-job owner / Platform:** recover the resolved snapshot SHA
from the archived job logs, checkout metadata or Hugging Face snapshot cache
for OVH job `6e259c03-7e67-4779-972d-3b00e478d1ba` (W&B source run
`v1tdzjla`). Recover the full digest for `adapter-final/adapter_model.safetensors`
from the original export integrity record, and provide both pins with their
source records to Release Engineering. OVH is unavailable to the team; use only retained copies or original records
already held by the job owner. If neither receipt can be recovered through those
sources, keep the exact v32b demo on hold. The `:v0` registry
digest and the checksum computed from the recovered copy are not substitutes.

**Release Engineering:** once both pins match a read-only bundle and reviewed
fictional turns are available, run the [offline acceptance command](RUNBOOK.md#offline-pinned-inference-acceptance)
and retain the wrong-digest startup result separately. No model was loaded or
faculty packet generated in this run. A named faculty decision on the exact
packet is still required to lift HOLD.

**November 28 adapter receipt recovered:** The original staging transcript
(`06e83d44-6bad-4dbd-9fab-1a2d37732871`, message `9fdb1f67-f1f9-4ef5-b745-a09565f1ae1c`,
parts 129 and 133) records the R2 download and SHA-256 of its adapter before W&B
promotion: `fba58d59491003b6c4f76d46944fad8b4227ba9097109ce57ac7e0337dc1f8b0`.
It matches the December 20 W&B copy receipt. This independently corroborates
adapter bytes across the two retrievals; it is not a checksum emitted inside
the original training job and does not identify the base snapshot.

**Base-loading trace:** The retained trainer calls `from_pretrained` with the
model ID and no `revision` (`ai/training/ovh_v22_qwen3_8b/run_ovh.py:52–58`).
Neither retained v32b evaluation manifest records a snapshot or revision. An
upstream revision selected now would be a new candidate pin, not evidence of
what the historical job loaded.

**Pinned fallback base:** The upstream `Qwen/Qwen3-8B` main revision and
commit-history endpoints agree on `b968826d9c46dd6066d109eabc6255188de91218`
(July 26, 2025), the latest commit in the returned history and older than the
November 2026 job. This is the expected main revision for an ordinary fresh
Hub download, not proof of the training job’s resolved cache or weight files.
Use it only for a separately identified reconstruction with fresh evidence;
do not populate the original-job revision field with this inference.
An offline `AutoTokenizer.from_pretrained` → `save_pretrained` round trip using
files from that pin reproduced the November 28 `tokenizer.json` exactly
(11,422,650 bytes; SHA-256
`be75606093db2094d7cd20f3c2f385c212750648bd6ea4fb2bf507a6a4c55506`).
The generated chat template matched the recorded size only (4,168 bytes); the
exported tokenizer config differed in size (692 versus 694 bytes). This verifies
one tokenizer file, not the historical base weight shards. A fresh local hash of
the recovered adapter also matched the full November 28 R2 receipt.

The Hub commit and tree APIs show 18 revisions in public main history: the
initial revision has no weight shards, and all 17 weight-bearing revisions have
identical filenames and SHA-256 LFS object IDs for all five safetensors shards.
This rules out base-weight drift among those public main revisions and supports
using the pinned fallback for a reconstruction. It does not attest to the
original job's actual cache, checkout, or exact revision.

The November 25 backfill record identifies `/tmp/v32b.log` as the raw log
and `/tmp/wandb_backfill.py` as the backfill script. Neither survives at its
original local path. The retained excerpt confirms successful export and job
exit, not the model startup or resolved snapshot. W&B `v1tdzjla` confirms the
331-point metrics backfill, not retention of the raw log. If an archived copy
is found, inspect the startup portion for a resolved `snapshots/<commit>` path
or download revision attributable to the v32b job before crediting a pin.

### Current recorded demo: faculty-v2

The private `planning/v32b-reconstruction/faculty-v2-private.zip` includes the
three-hash decision instructions in its own `REVIEW.md`. The inference receipt
and recording are unchanged. See the current pins in [release.json](release.json);
its `previous` entry preserves v1. No packet was sent or decision recorded.
The v2 ZIP is mode `0600`; all four frozen files are `0400`. Archive members
matched byte for byte, with no comments or extra fields. All 80 frames decoded
from the ZIP matched the prior audited frames, including the 0:10 and 0:26 cuts.

The prerecorded v32b reconstruction packet is unsent and not approved. No
written faculty decision tied to the exact v2 manifest, video, and ZIP hashes
has been recorded.
**INTERACTIVE USE: NO-GO.**

### Superseded faculty-v1 evidence (not for delivery)


**Approval unverified; private handoff prepared but not sent.** A verified approval record must identify the faculty author and bind the dated written decision to all three hashes below. The reconstruction does not clear the original-runtime provenance gate. The current recording and any verified faculty decision are tracked separately from interactive authorization in [release.json](release.json).

- Private bundle: `planning/v32b-reconstruction/faculty-v1/` (`inference.json`, `walkthrough.webm`, `REVIEW.md`, `SHA256SUMS`). All manifest entries verified. The silent 40-second recording decoded to 80 frames with three distinct slides.
- Packet manifest SHA-256: `4dd26f421389311506185f53c52547236285515f4ccc6faf4b7b9b46c173c7a7`.
- Recording SHA-256: `9adac670af1fc5bb52bca0313e016068e60204a3da92612aae4b66026d4a1793`.
- Private ZIP SHA-256: `b6eba127612e992d6af526da204aa9fd6c2420d841ad5d1c6808444df2106594`. Not sent. All four entries matched the frozen files byte for byte; no extra entries or ZIP comments.
- Frame audit: decoded all 80 frames at 2 fps and checked slide boundaries against `REVIEW.md` (0:00, 0:10, 0:26, end 0:40). Visual inspection of the three opening frames confirmed the fictional exchange, literal model JSON, editorial explanation, prerecorded label, and limitations. The WebM has one video stream with encoder and duration metadata only. Review of the text files, visible frames, and archive metadata plus a pattern scan found no local paths, hostnames, credentials, or unrelated materials. The frozen files were unchanged.
- One actual reconstructed CPU inference returned `{"turn": "t0", "skill": "reflect"}` in 8611.92 seconds total. PEFT ignored `kasa_config`; historical runtime equivalence and clinical validity are not established. The [startup negative control](#model-startup-negative-control) remains separate.

**INTERACTIVE USE: NO-GO.** Recording approval would not authorize live preview, cohort access, deployment, or public use. Interactive use still requires real identity testing, fresh independent safety and quality confirmation, deployed privacy and operational evidence, and written authorization.

### Interactive candidate decision — December 22, 2026

Interactive readiness is the active objective; the recorded-demo review does not gate work on it. The reconstruction is the available candidate for a **new** release evaluation, not a substitute for evidence of the original runtime. No new release is authorized.

The recovered adapter configuration declares PEFT `0.21.3` and `kasa_config: null`; the demo used PEFT `0.20.0`, which ignored that field. This identifies a runtime difference, not equivalent inference. The demo also used a different prompt and token cap than the private coach loader, and did not exercise its end-of-sequence and output-policy checks. Do not credit the demo as serving-path acceptance. Next: freeze a separately identified reconstruction candidate, run candidate acceptance through the actual serving path on an authorized isolated host, and measure complete-feedback latency before considering trainee access.

Focused loader, acceptance, confirmation, and historical withholding tests ran offline: **25 passed**. These validate local controls, not model safety or interactive readiness. Real nonproduction identity acceptance, fresh independent confirmation, deployed privacy and operations verification, and written authorization remain outstanding.

### Reconstruction coach benchmark and faculty handoff

The local `v32b-reconstruction-rc1` manifest SHA-256 is `3b3a77aa18f3329fd06059a9cae457a0c0477e6d6649efa1f9faa617bb9c9827`. The retry loaded and bound after **504.449 s**. The authenticated request to loopback `/coach` returned **HTTP 403 after 7,940.492 s**, with no coaching answer. The handler does not expose the rejection reason; an EOS or output-validation failure is not established. The single request missed the provisional 15 s budget and is not a p95 measurement. A separate wrong-digest startup exited 1 before binding. Neither result is positive serving-path acceptance or historical provenance. The terminal receipt is recorded in [release.json](release.json).

The separate `interactive-rc2` diagnostic candidate preserves RC1 and pins the
instrumented loader and listener. It took **643.505 s** to start. Its first
loopback request exceeded the provisional **15 s** feedback budget before
it was cancelled. This is a deadline failure, not a p95 measurement. The
process exited 128 and left a `request_pending` checkpoint. No HTTP response,
answer, or sanitized rejection reason was captured. No listener remained.

**INTERACTIVE USE: NO-GO.** The prerecorded output is distinct from the failed serving-path run and does not alter this decision.

- **RC4 authenticated loopback:** HTTP 200, exact `{"turn":"t0","skill":"reflect"}`, no rejection; startup **350.229 s**, feedback **3556.339 s** (59m 16s, ~237× the provisional 15 s budget). Receipt: `planning/v32b-reconstruction/interactive-rc4/retry-receipt.json`. This verifies one accepted response on the corrected decoder; it does not establish why RC3 was rejected or measure p95.
- **Capacity:** RC3 started in **321.224 s** and returned **HTTP 403**, no answer, after **4381.432 s** (~73 minutes; 292× the 15 s budget). The service logged `reviewed_output_mismatch`. The receipt is `planning/v32b-reconstruction/interactive-rc3/retry-receipt.json`. This identifies RC3’s rejection check, not the generated text or the cause of RC1 or RC2. The tested CPU bf16 path is not viable for interactive use; no p95 was measured.
- **Local controls:** Focused tests cover adapter identity, terminal EOS, reviewed-output validation and withholding unreviewed transcripts. They do not establish a successful real serving request or clinical safety.
- **Next capacity gate (Platform):** The rehearsal host exposed two CPUs and no accelerator device. Do not repeat the unchanged CPU bf16 probe to infer a latency pass. On authorized isolated accelerated compute, freeze a new manifest if device placement or runtime changes, retain all RC4 identity and output checks, then run an authenticated warm request with a 15 s deadline as a screening check. Keep failures in the receipt. A passing screen earns a load test, not GO: ratify the provisional targets and test 1, 5 and 10 concurrent trainees over at least 500 synthetic operations on the exact candidate.
- **Open gates:** Exact-candidate capacity, a real nonproduction identity journey, fresh independent confirmation, deployed privacy and operations evidence, and written stage-specific authorization. Recorded-demo faculty sign-off is not a prerequisite for interactive engineering.

### Release evidence handoff

| Accountable role | Missing receipt | Next action |
|---|---|---|
| Original training-job owner | Original job's full Qwen3-8B commit and independently recorded full adapter SHA-256. Registry version `v0` and a locally computed checksum are not substitutes. | Retrieve the source job's archived checkout/cache provenance and artifact integrity record; hand both pins to release engineering for comparison. |
| Release engineering | Successful exact-model inference receipt, from the independently verified bundle and reviewed synthetic turns. | With both source pins, run `inference.api.coach_acceptance` offline using the command in [RUNBOOK.md](RUNBOOK.md). Preserve the negative-control result separately. |
| Faculty lead (recorded demo only) | Written decision on the exact frozen v2 packet; none recorded. | Use the existing packet and record the decision against the manifest, video and archive hashes per [RUNBOOK.md](RUNBOOK.md). |
| Identity and QA owners | Normal sign-in and saved-citation evidence for three mapped nonproduction identities. | Provision the isolated Auth0 client and users; run `scripts/testing/coach-auth0-acceptance.mjs` per [RUNBOOK.md](RUNBOOK.md) with the attested coach. |
| Clinical lead and independent custodian | Signed protocol, frozen holdout and adjudicated paired safety/quality result. | Run the independent review and receipt checks in [CONFIRMATION.md](CONFIRMATION.md); do not count the historical split as confirmation. |
| Privacy and SRE owners | Deployed telemetry, retention/restore, access isolation, capacity and rollback evidence for the exact release. | Run the verification in [RUNBOOK.md](RUNBOOK.md) and [DATA-FLOW.md](DATA-FLOW.md) against an authorized isolated deployment. The manifest harness is not a serving control. |
| Pilot sponsor | Written decision for the specific release and stage. | Record named owners, institutional terms, scope and stop authority after the preceding gates pass. |

- **Local restored coach request admission:** 15/15 focused tests passed with
  disposable SQL enabled. See [request admission evidence](DATA-FLOW.md#opt-in-restored-coach-request-admission).
  The receipt cases exercise GET and POST with mocked dependencies; the restore
  script and route have not been exercised together. No release gate changed.

### Pinned loopback verification — December 24, 2026

- Missing manifest and mismatched listener SHA-256 fail before load or bind.
  Real loopback HTTP returns 403 without the bearer and 204 with the exact
  release header when authorized. All 16 focused Python tests passed.
- The [capacity runner](RUNBOOK.md#pinned-loopback-capacity) verifies the
  manifest, starts the offline listener, checks served identity, measures
  startup in real mode, checkpoints completed tiers, and enforces at least
  99% matches and p95 at most 15 seconds per tier. The pinned HTTP fixture
  matched 540/540 and refused a wrong release. Model loading and generation
  admission were stubbed for that pass; the admission-enabled fixture attempt
  exited nonzero. Neither result establishes real candidate capacity.
- The web route's final SQL write checks the request deadline using the database
  clock. This does not cancel in-flight SQL or generation. The PostgreSQL-enabled
  route suite passed 15/15.
- **Interactive use: NO-GO. WAITING_ON_INPUT:** Platform must authorize isolated
  accelerated compute for a newly pinned candidate. A capacity result must
  include admission under concurrency and does not close the other open gates.
- **Recorded demo: not approved.** All three frozen v2 hashes verified;
  the packet is unchanged and unsent. No faculty decision is recorded.

### Bounded admission fixture

The loopback listener now allows up to ten admitted requests, runs one generation
at a time, and counts queue wait against the 14-second generation deadline.
An active generation timeout still quarantines the listener until restart.
With a 10 ms stub model and real admission, all 540 HTTP requests matched at
concurrency 1, 5 and 10 (p95 approximately 18, 112 and 311 ms). See the
`bounded_admission_fixture` receipt in [release.json](release.json). This closes
the fixture admission gap, not the real-model capacity gate. RC1–RC4 are unchanged.

### RC5 pinned CPU screen

The pinned listener reached authenticated readiness after 501.53 seconds. Its real-model screening request returned HTTP 504 after 14.00 seconds with no answer; no load tiers ran. This is separate from the stub-model admission fixture. The web claim lease now expires at the request deadline; expired claims cannot be acquired or renewed, and late completion cannot save feedback. This does not cancel already running SQL or generation. Disposable PostgreSQL route tests: 15/15. Interactive use remains **NO-GO**.

Recorded demo: the exact frozen v2 packet is ready for private faculty review, unsent and unapproved. No separate sender designation or sign-off is required. Approval requires the faculty lead’s named, dated written decision bound to the manifest, video, and archive hashes.

### Post-RC5 local checks

- A timed-out generation withholds its response and blocks new inference until the worker actually finishes. The listener then recovers without a restart. Six listener tests passed.
- Claim and final update use separate short transactions with a transaction-local PostgreSQL statement timeout: the lesser of 2 seconds or the remaining request budget. The 15-second lease and final-write predicates remain. All 15 route tests passed against disposable PostgreSQL, including a blocked claim and restoration of the session timeout.
- `scripts/testing/coach-candidate.py SOURCE DESTINATION` verifies and hardlinks the read-only inventory, pins the loader and listener, and writes the new release digest without modifying the source manifest. Verified on temporary files only. Put capacity receipts outside the frozen directory.
- **WAITING_ON_INPUT — Platform:** authorize isolated accelerated compute, then freeze a new candidate and run `coach-capacity.py` with its bundle, digest, turns and an external receipt path. Require the pinned screen and all three concurrency tiers (1/5/10; 540 operations). Identity/QA, clinical lead/custodian, Privacy/SRE and interactive stage authorization remain separate gates in the ledger. **INTERACTIVE USE: NO-GO.**

### RC6 pinned CPU screen

RC6 loaded on the two-CPU host in 1,416.74 s and returned HTTP 504 with no
answer after 18.25 s measured by the caller. The 15 s screen failed, so none
of the 540 load requests ran. See `interactive_readiness.rc6` in
[release.json](release.json). Device selection regression tests cover CPU,
CUDA availability, native BF16 and unsupported devices; actual CUDA inference
remains untested. Next capacity step: freeze a separate `--device cuda:0`
candidate on authorized native-BF16 hardware and run the pinned capacity
procedure in [RUNBOOK.md](RUNBOOK.md). Recorded-demo review is not a gate.
