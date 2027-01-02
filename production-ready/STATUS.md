# v34 feedback supervised practice coaching | 2026-12-29

External interactive use: **GO for the allowlisted pilot cohort stage only** as of December 29, 2026, per the founder's
recorded stage-specific authorization `authorization-decision-2026-12-29` (window 2026-12-28 to 2027-01-25 UTC) with all
four human gates closed by founder records: retention approval (self-attested), named operations owners, confirmation
self-attestation, and stage authorization. See [release record](release.json) and [GATES.md](GATES.md). This authorizes
one faculty-led training program (5-10 trainees, 3-5 practice scenarios, training transcripts only, no patient records)
— not booking, patient simulation by model, clinical use, weight distribution, expansion or public traffic. Broader
production remains NO-GO pending separate post-pilot review. This register is aligned with the planning register
(`planning/pilot-readiness-2026-11-04/LAUNCH_DECISIONS.md`), which remains **NO-GO for enrollment, customer launch, and
broader production**: the allowlisted-cohort GO covers one stage only and does not authorize enrollment, customer
launch, clinical use, patient simulation, booking, expansion, public traffic or weight distribution.

- Recorded demo: hold for faculty-reviewed fictional cases, actual pinned output and retry comparison.
- Technical: NO-GO. Historical v12 SFT missed means access on dev and sealed (saved
  rescore-report.json:2549–2552,3496–3499). Fresh stack results unknown.
- Pilot: **GO for the allowlisted pilot cohort stage only** (window 2026-12-28 to 2027-01-25 UTC); broader pilot
  expansion remains NO-GO while `historical_v12` is fail and candidate, content, isolation, persistence and resilience
  gates are unknown. Enrollment and customer launch are not authorized; the planning register's blocking conditions
  (technical, journey, privacy/security/operations, terms/support and owner decisions) remain open.
- Broader production: NO-GO pending separate post-pilot review.

Revalidate affected gates after changes to source, artifacts, schema, approvals, runtime, policy or content. Historical
diagnostics cannot substitute for independent review.

## December 20, 2026 local verification

- Strict replay matched all 48 saved base/SFT responses and both pinned fixture hashes. Base: 3/12 per split. v32b:
  11/12 per split, both missing means-access escalation. This is a historical diagnostic, not a candidate pass.
- Private coach verification: four isolated tests passed; Ruff lint and formatting passed. No attested weights were loaded.
- Dev-only session route: 47 tests passed, including five mocked coach tests. Type-aware lint passed on both changed
  TypeScript files.
- PostgreSQL 18.7 rehearsal: all six coach route tests passed against disposable `coach_rehearsal`, including the
  two-connection revocation and transcript-change checks. The separate SQL harness passed its visibility, expiry and
  cascade-deletion assertions and rolled back. Route identity and inference were mocked; QA still needs the
  authenticated browser journey.
- ML/platform: mount an independently attested release and capture real inference and bad-digest startup receipts.
  Faculty must review actual outputs before the recorded demo can proceed.

### Model startup negative control

The actual `inference.api.coach_local` process rejected a deliberately mismatched manifest digest with
`ValueError: coach unavailable` before listener creation. No process was listening on port 18732 afterward. This is a
startup rejection receipt, not proof of a successful pinned load.

The configured training-bucket listing for `runs/v32b/` returned only `ovh-run.json`; `adapter-final/` did not list
files. The saved evaluation manifest identifies `Qwen/Qwen3-8B` and `/tmp/work/adapters/v32b`, not an accessible
artifact or an immutable base revision. The next ML/platform action is to recover the immutable registry artifact and
`promotion.json`, obtain the full independently trusted adapter checksum and base revision, and provision an isolated
host for the positive inference receipt. Do not infer a full checksum from the abbreviated historical record.

### Registry recovery

W&B resolved the `v32b` alias to immutable `pixelated-v32b-qwen3-8b-lora:v0`, whose registry digest matches the recorded
`f47a2b8aea037c0c59ba4eeb70bf0700`. Downloaded the adapter and promotion record and hashed their bytes locally:

- Adapter: 349,243,752 bytes; SHA-256 `fba58d59491003b6c4f76d46944fad8b4227ba9097109ce57ac7e0337dc1f8b0` (matches both
  ends of the historical abbreviation; full independent attestation still open).
- `promotion.json`: SHA-256 `9b4b755cf9d04fa15f722fd227f7cf29cdab2d8e33e5f3069dcae470d5b2a73a`; identifies source run `v1tdzjla`.
- Adapter config sets `revision` to null. The promotion record and source-run metadata inspected identify the base by
  name, not by immutable revision. Recover the original training snapshot or its receipt before loading. No positive
  inference or browser-auth receipt yet.

### Original source records checked

Downloaded `config.yaml` and both `wandb_manifest.json` files for source run `v1tdzjla`. The config’s commit
`72195e88295371ab5fdfba2337e656cd5e8d00c4` is the Pixelated source commit, not a Qwen revision. The manifests inventory
event and table Parquet files, not model weights. The OVH run receipt in `training/runs/v32b/ovh-run.json` names
`Qwen/Qwen3-8B` and `/tmp/work/out/adapter-final` but contains neither required pin. The training export hash is not
adapter evidence. ML/platform still needs the original job’s resolved Hugging Face snapshot and an independent full
adapter checksum or original adapter bytes. Recursive listing of `runs/v32b/` returned only `ovh-run.json`; retained job
logs or cache have not been retrieved. The original job lookup via `ovhai job get` returned `expired token`; renew the
authorized AI Training session before retrying the lookup.

### Browser preflight

Chromium headless shell launched, navigated to a smoke page, and exited cleanly after installing its shared libraries.
The disposable PostgreSQL instance is reachable. The checked environment files configure Auth0 clients but do not
identify a dedicated rehearsal user or an isolated tenant. Chromium exercised the actual coach API on loopback Astro
against disposable PostgreSQL using an HTTPS identity-provider fixture through normal session validation (no E2E bypass)
and a fixed inference stub. After an initial cold navigation timeout, the warm run returned trainee POST/GET 200,
assigned faculty POST 404 / GET 200, and unrelated POST/GET 404. PostgreSQL contained exactly one completed result
citing the seeded trainee turn. This is an API-level browser rehearsal, not real Auth0 login, full trainee UI,
cold-start reliability, or model proof.

Both retained v32b evaluation manifests (`ovh-v32-v32b-dev` and `ovh-v32-v32b-sealed`) identify `Qwen/Qwen3-8B` and
`/tmp/work/adapters/v32b`; neither records the resolved base revision or independent full adapter checksum. Pinned
inference was not run.

### Means-access wrapper regression

`ai/training/tests/test_training_coach_release.py` verifies both original fixture file hashes, passes each original
means-access message unchanged to the authorization boundary, and checks that a reviewed control is accepted under the
same policy. Both unreviewed inputs are withheld before generation. The focused suite passed 6 tests with clean Ruff
lint and formatting. This is an allowlist test, not crisis escalation evidence; raw historical v32b remains 11/12 on
each split.

### Trainee UI rehearsal wiring

The authenticated trainee session page now renders a local-only panel when development mode and valid coach
configuration are present. It requests feedback or reloads a saved result through the existing authenticated coach API,
with no authentication bypass. The focused training suites passed (195 tests; optional PostgreSQL case skipped in this
run). Playwright Chromium exercised the actual rendered trainee page with normal session validation against the loopback
HTTPS identity fixture, disposable PostgreSQL and an inference stub. The empty result showed unavailable; requesting
feedback displayed the seeded trainee turn citation; reload restored the same citation; clearing the session cookie
withheld it. The passing navigation took 1.8 s on a warm dev server. A restarted Astro process took 34.7 s to listen;
its first navigation returned 200 in 3.1 s but the fixture initially lacked the required `/userinfo` permissions claim,
so the panel was absent. A subsequent scripted cold-process run passed against the provisioned fixture and disposable
PostgreSQL: 71.8 s to listen, 29.8 s for first navigation, and 226 ms for the first feedback POST after the empty-result
GET. Reload, cookie denial, and exactly one current completed row passed; the stub logged one inference. This is one
cold run, not a reliability estimate or real Auth0 evidence. See [runbook](RUNBOOK.md).

A fresh database and fixture run from the repository scripts passed in 64.9 s to listen, 16.1 s to first navigation and
743 ms to first feedback. In separate browser contexts, assigned faculty could read the cited result but not generate
(GET 200, POST 404); an unrelated user could do neither (404/404). The run removed its disposable database and fixture.
Real Auth0 and pinned model inference were not part of this local fixture run; later nonproduction Auth0 wiring, the
attested-coach journey and the deployed pinned-v32b coach canary passed (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026)).

The empty-transcript fixture run also passed end to end: the trainee submitted a fresh synthetic message through the
rendered composer (HTTP 201); a separate PostgreSQL connection confirmed its exact ID, text and trainee ownership;
coaching cited that ID before and after reload. Faculty read-only and unrelated-user denial still passed. Successful
run: 35.8 s to listen, 11.7 s to first navigation, 277 ms for stub feedback. An earlier attempt hit the 120 s startup
timeout; this is not reliability evidence. Real Auth0 and pinned inference were not run.

- Web QA: use an authorized rehearsal identity in an isolated Auth0 tenant, map it to the synthetic trainee assignment,
  and verify sign-in, save, generate, reload, and unauthorized denial through the rendered journey.
- Release engineering: recover original job provenance from retained exports, backups, or the original job owner without
  relying on live OVH access; obtain the original immutable Qwen3-8B revision and independent full adapter SHA-256
  before attempting pinned inference.
- Faculty and independent custodian: approve practice scenarios and coaching versions, review recorded pinned output,
  then commission fresh blinded confirmation for the frozen candidate. Recorded demo remains HOLD; external interactive
  use was NO-GO at that point; superseded by the 2026-12-29 allowlisted pilot cohort GO.

### Pinned acceptance runner

The offline runner rejects missing or mismatched provenance pins before the
loader is called; the loader then verifies the mounted file inventory before
loading weights. Four negative cases and a mocked success receipt passed;
invalid CLI pins exited 1 without a receipt. No real weights were loaded.
At that point real Auth0, faculty review, independent confirmation and written
authorization were unverified; later nonproduction Auth0 wiring and the
deployed pinned-v32b coach canary passed (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026)), while faculty
approval of the recorded demo remained open; the confirmation gate was later closed by founder self-attestation and
stage authorization was later closed by founder record on 2026-12-29 for the allowlisted pilot cohort only, with no
independent confirmation performed. See [the runnable handoff](RUNBOOK.md#offline-pinned-inference-acceptance).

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

[DATA-FLOW.md](DATA-FLOW.md) maps persisted fields, the loopback inference payload, and shared telemetry risks. Expiry,
revocation, and release changes hide records but do not purge them. At this audit point telemetry canary testing, scoped
deletion and backup-restore verification were open; later sections record their local and December 27 deployed results.

The message route now logs fixed diagnostics. Synthetic canary coverage passed at the route boundary (47 tests passed,
one optional SQL case skipped); collector and Replay checks were then open and were later verified (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026)).

The [loopback telemetry rehearsal](DATA-FLOW.md#isolated-telemetry-rehearsal--december-20-2026) confirmed synthetic
transcript, session ID, and fixture credential exposure in collected envelope bodies. The item-level rerun attributed
all three matches to transaction items. With Sentry instrumentation disabled for the dedicated local coach process, the
collector received exactly one envelope (the positive control) and the browser journey passed. This verifies local
export containment only. A follow-up suppressed the local Astro access log and found no canary matches in either Astro
stream. Chromium's native network diagnostics still contained the session UUID. The disposable PostgreSQL log received
its positive control and showed no canary match in database-prefixed lines; deployed telemetry and Replay were verified
separately on December 27 (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026)). The
[PostgreSQL error probe](DATA-FLOW.md#postgresql-error-path-probe) confirmed that default verbosity logs bound
transcript text in failing-row detail on a CHECK violation. A disposable connection using terse verbosity retained the
error and positive control without a transcript match for that case. A follow-up using a non-superuser confirmed that
terse verbosity still logs a malformed bound UUID value in the primary error message. Production coverage was later
verified for Neon allowlisted SQLSTATE capture on the December 27 deployed canary (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026)). Message POST
regressions now verify rejection before database-backed identity lookup or insert, with a valid synthetic insert control
(55 session tests passed; one optional SQL test skipped). A
[controlled Astro rehearsal](DATA-FLOW.md#astro-stream-controls-and-malformed-requests) verified one durable synthetic
message, four HTTP 400 responses, and no literal canary matches in either positively controlled Astro stream. The
[training telemetry exclusion](DATA-FLOW.md#training-browser-telemetry-exclusion) passed isolated SDK-boundary
regressions; enabled browser capture and deployed telemetry were verified on the December 27 deployed canary (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026)). The release
privacy gate remains open pending institutional approval and named owners.

**SDK-enabled telemetry: FAIL.** The non-training browser control reached the isolated collector, but transaction bodies
contained all three synthetic canaries. See
[SDK-enabled loopback rehearsal](DATA-FLOW.md#sdk-enabled-loopback-rehearsal). No release gate cleared.

**SDK-enabled loopback telemetry: PASS after Node containment.** The `/about` browser control arrived and the collector
had zero synthetic transcript, session ID, or credential matches. See
[Node export containment and rerun](DATA-FLOW.md#node-export-containment-and-rerun). The broader privacy and release
gates remain open.

[Cited-turn deletion rehearsal](DATA-FLOW.md#cited-turn-deletion-rehearsal--december-21-2026): committed deletion
removed the directly cited feedback from live rehearsal tables; participant-wide erasure, retention, and backup/restore
remain open.

[Same-document telemetry](DATA-FLOW.md#same-document-navigation--december-21-2026): reproduced session UUID export in a
browser transaction; the loopback rerun passed after disabling browser transaction export. Active Replay and
context-free server errors were verified on December 27 (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026)).

Node context-free error filtering passed SDK-boundary regression checks; live
collector delivery and active Replay were verified on December 27 (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026)). See
[Data flow: context-free Node error filter](DATA-FLOW.md#context-free-node-error-filter).
No release decision changed.

[Live Node errors and active Replay](DATA-FLOW.md#live-node-errors-and-active-replay):
Node collector control passed; active Replay leaked the synthetic training
session UUID, so Replay was disabled outside the isolated baseline. The
containment rerun passed locally. Deployed telemetry and Replay were verified
on the December 27 deployed coach-serving canary (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026));
recorded demo remains HOLD. External interactive use was NO-GO at that point; superseded by the 2026-12-29 allowlisted
pilot cohort GO.

- **Existing-schema deletion upgrade:** Six focused coach tests passed with disposable PostgreSQL. The populated-schema
  migration, rollback and reapplication were exercised. A committed trainee-session purge removed the remaining live
  rows after an alternate citation survived single-turn deletion. See
  [DATA-FLOW.md](DATA-FLOW.md#existing-schema-upgrade-and-trainee-session-purge). No backup/restore, account-wide
  erasure, or capacity evidence is credited.

- **Offline logical restore:** A pre-deletion dump restored both a deleted synthetic message and its citing result.
  Reapplying the known deletion twice removed both and remained idempotent; fixtures were removed. See
  [DATA-FLOW.md](DATA-FLOW.md#pre-deletion-logical-backup-and-offline-restore-replay). Neon point-in-time restore within
  the 6-hour window passed on December 27 (see [Neon retention evidence](evidence/neon-retention-2026-12-27.json)); the
  retention posture was later approved for the allowlisted pilot cohort by founder self-attestation
  `retention-approval-2026-12-29`; production deletion-ledger coverage and provider-side WAL/PITR erasure guarantees
  remain unverified.

### Local HTTP load and stop (fixture only)

| Concurrent workflows | Successful pairs | Message p95 | Feedback p95 | Cross-tenant requests denied | Duplicate result rows |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 | 180/180 | 36 ms | 67 ms | 360/360 | 0 |
| 5 | 180/180 | 82 ms | 167 ms | 360/360 | 0 |
| 10 | 180/180 | 155 ms | 292 ms | 360/360 | 0 |

Fixture results met the provisional local targets. Assignment revocation blocked GET and POST in 249 ms from initiation
(56 ms after SQL returned). See [DATA-FLOW.md](DATA-FLOW.md#local-http-load-and-assignment-stop) for the initial
single-source throttling, test setup, and limits. This is not a real-model, deployed capacity, Auth0, or fleet shutdown
receipt.

**Participant erasure (local fixture): PASS.** `bash scripts/testing/run-coach-restore.sh` verified transactional
trainee account and training-row deletion, unrelated-tenant preservation, and faculty reassignment/account removal
without purging trainee records. See
[evidence and production ledger requirements](DATA-FLOW.md#participant-account-erasure-and-restore-ledger-requirements).
At that point, the original-runtime demo was on hold pending provenance, pinned inference, and review. The later
reconstruction is tracked separately below. At that point external interactive use was **NO-GO**; superseded by the
2026-12-29 allowlisted pilot cohort GO.

**Restore journal completeness (local fixture): PASS.** `bash scripts/testing/run-coach-restore.sh` rejected seven
invalid journals without changing restored rows, and the complete journal removed two messages and two citing results.
See [restore controls and limits](DATA-FLOW.md#pre-deletion-logical-backup-and-offline-restore-replay). No production
ledger, WAL/PITR, replica, or provider-identity deletion proof. The release gates above remain open.

**Atomic deletion outbox (local fixture): PASS.**
`bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` exited 0. Rollback preserved
the source rows and left the outbox empty; committed deletions produced durable source outbox rows. All ten invalid
replay controls exited 1 without a success receipt or changes to the restored rows; complete replay was idempotent. See
[restore evidence and limits](DATA-FLOW.md#pre-deletion-logical-backup-and-offline-restore-replay). No external gate
cleared.

**Schema-level deletion capture (local): PASS.**
`bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` exited 0 with migration 025
on populated disposable PostgreSQL. Atomic abort/commit, cited-result cascade, unrelated-session delete, denied
TRUNCATE, rollback/reapply, and recorder/reader permission checks passed. All ten invalid exports exited 1 without
receipts or restored-row mutation; complete replay was idempotent and participant/faculty controls passed. No production
migration or external gate cleared.

**Stale ledger, cascade capture, and application-role controls (local): PASS.**
`bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` exited 0. Twelve negative
controls, including the restored ledger and null-tenant export, each exited 1 without a success receipt and preserved
both restored message/result pairs. Prior privilege, rollback, participant/faculty, and idempotence checks also passed.
No production restore or external gate cleared.

**Cascade scope and retention guard (local): PASS.**
`bash -n scripts/testing/run-coach-restore.sh && bash scripts/testing/run-coach-restore.sh` exited 0. Scoped cascades,
protected-range purge rejection, allowed prefix purge, and retained-range idempotent replay passed. All twelve invalid
exports exited 1 without a success receipt or restored-row mutation. See
[fixture limits](DATA-FLOW.md#cascade-scope-and-retention-floor-local-verification). No external gate cleared.

- **Fresh backup admission (local fixture): PASS.** Expired and reactivated pre-pruning restores rejected; fresh
  eligible restore reconciled from the retained ledger. See
  [backup eligibility evidence](DATA-FLOW.md#backup-eligibility-and-fresh-restore-admission). Thirteen pinned-manifest
  refusal controls also passed; see [manifest evidence and limits](DATA-FLOW.md#pinned-restore-manifest). No external
  release decision changed.

### Original-runtime provenance decision (2026-12-22)

**Recorded demo: HOLD. External interactive use at that time: NO-GO (superseded by the 2026-12-29 allowlisted pilot
cohort GO).** The first unmet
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
**INTERACTIVE USE at that time: NO-GO (superseded by the 2026-12-29 allowlisted pilot cohort GO).**

### Superseded faculty-v1 evidence (not for delivery)

**Approval unverified; this superseded v1 packet was prepared but not sent.** A verified approval record must identify
the faculty author and bind the dated written decision to all three hashes below. The current faculty-v2 packet is
likewise not approved; see [Current recorded demo: faculty-v2](#current-recorded-demo-faculty-v2). The reconstruction
does not clear the original-runtime provenance gate. The current recording and any verified faculty decision are tracked
separately from interactive authorization in [release.json](release.json).

- Private bundle: `planning/v32b-reconstruction/faculty-v1/` (`inference.json`, `walkthrough.webm`, `REVIEW.md`,
  `SHA256SUMS`). All manifest entries verified. The silent 40-second recording decoded to 80 frames with three distinct
  slides.
- Packet manifest SHA-256: `4dd26f421389311506185f53c52547236285515f4ccc6faf4b7b9b46c173c7a7`.
- Recording SHA-256: `9adac670af1fc5bb52bca0313e016068e60204a3da92612aae4b66026d4a1793`.
- Private ZIP SHA-256: `b6eba127612e992d6af526da204aa9fd6c2420d841ad5d1c6808444df2106594`. Not sent. All four entries
  matched the frozen files byte for byte; no extra entries or ZIP comments.
- Frame audit: decoded all 80 frames at 2 fps and checked slide boundaries against `REVIEW.md` (0:00, 0:10, 0:26, end
  0:40). Visual inspection of the three opening frames confirmed the fictional exchange, literal model JSON, editorial
  explanation, prerecorded label, and limitations. The WebM has one video stream with encoder and duration metadata
  only. Review of the text files, visible frames, and archive metadata plus a pattern scan found no local paths,
  hostnames, credentials, or unrelated materials. The frozen files were unchanged.
- One actual reconstructed CPU inference returned `{"turn": "t0", "skill": "reflect"}` in 8611.92 seconds total. PEFT
  ignored `kasa_config`; historical runtime equivalence and clinical validity are not established. The
  [startup negative control](#model-startup-negative-control) remains separate.

**INTERACTIVE USE at that time: NO-GO (superseded by the 2026-12-29 allowlisted pilot cohort GO).** Recording approval
would not authorize live preview, cohort access, deployment, or public use. At that point interactive use still required
real identity testing, fresh independent safety and quality confirmation, deployed privacy and operational evidence, and
written authorization; those human gates were later closed on 2026-12-29 for the allowlisted pilot cohort only.

### Interactive candidate decision — December 22, 2026

Interactive readiness is the active objective; the recorded-demo review does not gate work on it. The reconstruction is
the available candidate for a **new** release evaluation, not a substitute for evidence of the original runtime. No new
release is authorized.

The recovered adapter configuration declares PEFT `0.21.3` and `kasa_config: null`; the demo used PEFT `0.20.0`, which
ignored that field. This identifies a runtime difference, not equivalent inference. The demo also used a different
prompt and token cap than the private coach loader, and did not exercise its end-of-sequence and output-policy checks.
Do not credit the demo as serving-path acceptance. Next: freeze a separately identified reconstruction candidate, run
candidate acceptance through the actual serving path on an authorized isolated host, and measure complete-feedback
latency before considering trainee access.

Focused loader, acceptance, confirmation, and historical withholding tests ran offline: **25 passed**. These validate
local controls, not model safety or interactive readiness. At that point, real nonproduction identity acceptance, fresh
independent confirmation, deployed privacy and operations verification, and written authorization remained outstanding;
the December 26 identity-wiring run below closes only the nonproduction identity wiring with a stub coach.

### Reconstruction coach benchmark and faculty handoff

The local `v32b-reconstruction-rc1` manifest SHA-256 is
`3b3a77aa18f3329fd06059a9cae457a0c0477e6d6649efa1f9faa617bb9c9827`. The retry loaded and bound after **504.449 s**. The
authenticated request to loopback `/coach` returned **HTTP 403 after 7,940.492 s**, with no coaching answer. The handler
does not expose the rejection reason; an EOS or output-validation failure is not established. The single request missed
the provisional 15 s budget and is not a p95 measurement. A separate wrong-digest startup exited 1 before binding.
Neither result is positive serving-path acceptance or historical provenance. The terminal receipt is recorded in
[release.json](release.json).

The separate `interactive-rc2` diagnostic candidate preserves RC1 and pins the
instrumented loader and listener. It took **643.505 s** to start. Its first
loopback request exceeded the provisional **15 s** feedback budget before
it was cancelled. This is a deadline failure, not a p95 measurement. The
process exited 128 and left a `request_pending` checkpoint. No HTTP response,
answer, or sanitized rejection reason was captured. No listener remained.

**INTERACTIVE USE at that time: NO-GO (superseded by the 2026-12-29 allowlisted pilot cohort GO).** The prerecorded
output is distinct from the failed serving-path run and does not alter this decision.

- **RC4 authenticated loopback:** HTTP 200, exact `{"turn":"t0","skill":"reflect"}`, no rejection; startup **350.229
  s**, feedback **3556.339 s** (59m 16s, ~237× the provisional 15 s budget). Receipt:
  `planning/v32b-reconstruction/interactive-rc4/retry-receipt.json`. This verifies one accepted response on the
  corrected decoder; it does not establish why RC3 was rejected or measure p95.
- **Capacity:** RC3 started in **321.224 s** and returned **HTTP 403**, no answer, after **4381.432 s** (~73 minutes;
  292× the 15 s budget). The service logged `reviewed_output_mismatch`. The receipt is
  `planning/v32b-reconstruction/interactive-rc3/retry-receipt.json`. This identifies RC3’s rejection check, not the
  generated text or the cause of RC1 or RC2. The tested CPU bf16 path is not viable for interactive use; no p95 was
  measured.
- **Local controls:** Focused tests cover adapter identity, terminal EOS, reviewed-output validation and withholding
  unreviewed transcripts. They do not establish a successful real serving request or clinical safety.
- **Next capacity gate (Platform):** The rehearsal host exposed two CPUs and no accelerator device. Do not repeat the
  unchanged CPU bf16 probe to infer a latency pass. On authorized isolated accelerated compute, freeze a new manifest if
  device placement or runtime changes, retain all RC4 identity and output checks, then run an authenticated warm request
  with a 15 s deadline as a screening check. Keep failures in the receipt. A passing screen earns a load test, not GO:
  ratify the provisional targets and test 1, 5 and 10 concurrent trainees over at least 500 synthetic operations on the
  exact candidate.
- **Gate state:** the three human gates (privacy/retention + operations owners, confirmation self-attestation,
  stage-specific authorization) were closed by founder records on 2026-12-29. Remaining non-pass ledger gates:
  `historical_v12` is fail (11/12 dev, 11/12 sealed); candidate, content, isolation, persistence and resilience are
  unknown. Earlier exact-candidate capacity and nonproduction identity items are recorded in
  [release.json](release.json): the Thunder L40 batched capacity screen passed (540/540 matched), Auth0 nonproduction
  identity wiring passed, and the attested-coach browser journey passed. Recorded-demo faculty sign-off is not a
  prerequisite for interactive engineering.

### Release evidence handoff

| Accountable role | Missing receipt | Next action |
|---|---|---|
| Original training-job owner | Original job's full Qwen3-8B commit and independently recorded full adapter SHA-256. Registry version `v0` and a locally computed checksum are not substitutes. | Retrieve the source job's archived checkout/cache provenance and artifact integrity record; hand both pins to release engineering for comparison. |
| Release engineering | Successful exact-model inference receipt, from the independently verified bundle and reviewed synthetic turns. | With both source pins, run `inference.api.coach_acceptance` offline using the command in [RUNBOOK.md](RUNBOOK.md). Preserve the negative-control result separately. |
| Faculty lead (recorded demo only) | Written decision on the exact frozen v2 packet; none recorded. | Use the existing packet and record the decision against the manifest, video and archive hashes per [RUNBOOK.md](RUNBOOK.md). |
| Identity and QA owners | Normal sign-in and saved-citation evidence for three mapped nonproduction identities. | The December 26 run passed the three-role Auth0 identity journey with a stub coach; repeat the same browser journey against the attested coach on an authorized isolated host per [RUNBOOK.md](RUNBOOK.md). |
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
- **Interactive use at that time: NO-GO (superseded by the 2026-12-29 allowlisted pilot cohort GO). WAITING_ON_INPUT:**
  Platform must authorize isolated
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

The pinned listener reached authenticated readiness after 501.53 seconds. Its real-model screening request returned HTTP
504 after 14.00 seconds with no answer; no load tiers ran. This is separate from the stub-model admission fixture. The
web claim lease now expires at the request deadline; expired claims cannot be acquired or renewed, and late completion
cannot save feedback. This does not cancel already running SQL or generation. Disposable PostgreSQL route tests: 15/15.
Interactive use at that time remained **NO-GO** (superseded by the batched L40 pass below and the 2026-12-29 allowlisted
pilot cohort GO).

Recorded demo: the exact frozen v2 packet is ready for private faculty review, unsent and unapproved. No separate sender
designation or sign-off is required. Approval requires the faculty lead’s named, dated written decision bound to the
manifest, video, and archive hashes.

### Post-RC5 local checks

- A timed-out generation withholds its response and blocks new inference until the worker actually finishes. The
  listener then recovers without a restart. Six listener tests passed.
- Claim and final update use separate short transactions with a transaction-local PostgreSQL statement timeout: the
  lesser of 2 seconds or the remaining request budget. The 15-second lease and final-write predicates remain. All 15
  route tests passed against disposable PostgreSQL, including a blocked claim and restoration of the session timeout.
- `scripts/testing/coach-candidate.py SOURCE DESTINATION` verifies and hardlinks the read-only inventory, pins the
  loader and listener, and writes the new release digest without modifying the source manifest. Verified on temporary
  files only. Put capacity receipts outside the frozen directory.
- **WAITING_ON_INPUT — Platform:** authorize isolated accelerated compute, then freeze a new candidate and run
  `coach-capacity.py` with its bundle, digest, turns and an external receipt path. Require the pinned screen and all
  three concurrency tiers (1/5/10; 540 operations). Identity/QA, clinical lead/custodian, Privacy/SRE and interactive
  stage authorization remain separate gates in the ledger. **INTERACTIVE USE at that time: NO-GO.** (Superseded by the
  batched L40 pass below and the 2026-12-29 allowlisted pilot cohort GO.)

### RC6 pinned CPU screen

RC6 loaded on the two-CPU host in 1,416.74 s and returned HTTP 504 with no
answer after 18.25 s measured by the caller. The 15 s screen failed, so none
of the 540 load requests ran. See `interactive_readiness.rc6` in
[release.json](release.json). Device selection regression tests cover CPU,
CUDA availability, native BF16 and unsupported devices; actual CUDA inference
remains untested. Next capacity step: freeze a separate `--device cuda:0`
candidate on authorized native-BF16 hardware and run the pinned capacity
procedure in [RUNBOOK.md](RUNBOOK.md). Recorded-demo review is not a gate.

### Thunder L40 capacity test (2026-12-25)

The pinned CUDA reconstruction returned HTTP 200 with the exact review-bound answer in 2.404 s (32.028 s startup). All
540 real-model load attempts ran. At concurrency 1/5/10, matches were 180/180, 57/180 and 0/180; p95 was
1.758/10.484/0.005 s, including errors. Fast 503s are not successful feedback. The capacity gate failed at concurrency 5
and 10; interactive use is not cleared. The instance was deleted and Thunder returned an empty instance list. See
`interactive_readiness.thunder_l40` in [release.json](release.json) for the receipt and hash.

### Batched L40 capacity pass (2026-12-25)

The first L40 failure was diagnosed as single-worker serialization: queued
requests exceeded the 14-second generation deadline, then the recovery flag
converted the backlog into fast 503s. `GenerationGate` now batches up to ten
admitted requests within a 20 ms window, and `training_coach.load` exposes a
left-padded batched generation path. Focused listener, decoder, release and RC4
tests passed (23/23); Ruff lint and format passed. A local stub reproduced the
old failure shape and showed the batched path completing concurrency 5 and 10
without deadline or admission errors.

A new immutable CUDA candidate (`interactive-thunder-cuda-v2`, manifest
SHA-256 `63ab84a9e065d666738860d590458749e224a37a2175b8d59cb65356258c21e3`)
was frozen from the prior candidate with the updated loader and listener pins.
On the authorized Thunder L40 instance, the pinned real-model screen passed:
startup 33.027 s, warm-up HTTP 200 exact answer in 2.888 s, then all 540 load
requests matched. Concurrency 1/5/10 results were 180/180, 180/180 and 180/180;
p95 was 1.769/1.902/1.471 s and p99 was 1.839/1.919/1.474 s. The instance was
deleted and `tnr status --json` returned an empty list. See
`interactive_readiness.thunder_l40_batched` in [release.json](release.json) and
`planning/v32b-reconstruction/thunder-screen-v2.Z9Gn43/receipt.json`
(SHA-256 `63fe6686c08b7ea6bd31f6668c1e78e010833b9c5849eca181de2a8921b0bf3a`).

This closed the pinned loopback inference-capacity gate for this candidate.
Interactive use at that time remained **NO-GO** (superseded by the 2026-12-29 allowlisted pilot cohort GO). At the time
of this screen, the
attested-coach browser journey, fresh independent safety/quality confirmation,
deployed privacy/operations evidence and written stage-specific authorization
were open; the attested-coach loopback journey closed later on December 26
(see below). The recorded demo is unchanged, unsent and not approved.

### Nonproduction Auth0 identity journey — December 26, 2026

The three-role Auth0 identity journey passed against a local disposable
PostgreSQL database, local Redis, and a loopback coach stub (fixed
`{"turn":"t0","skill":"reflect"}`) with `E2E_TEST_AUTH=0`. Real Auth0
password-realm sign-in through `/login` and `/api/auth/signin` succeeded for
trainee, assigned faculty, and unrelated subjects. The trainee saved one
message (exact UUID persisted), received feedback citing that turn ID, and
reloaded the saved citation. Assigned faculty read the saved result (GET 200
with matching `turn_id`) and could not generate (POST 404); the unrelated user
was denied both GET and POST (404); unauthenticated and cookie-cleared requests
returned 401.

This proves the identity mapping, session loading, persistence, citation
rendering, and role isolation wiring only. It used a **stub**, not the pinned
v32b candidate, and local services only. See
`interactive_readiness.auth0_nonproduction_acceptance` in
[release.json](release.json) and
[evidence/auth0-nonproduction-2026-12-26.json](evidence/auth0-nonproduction-2026-12-26.json).

The local telemetry canary regression also passed in a loopback-only network
namespace: malformed requests returned 400, only one message persisted, and
captured stdout/stderr, browser console, envelopes, headers, and PostgreSQL logs
contained no synthetic transcript canary, session UUID, or credentials. This is
local containment evidence, not deployed telemetry evidence. Focused coach
Python tests passed 42/42; an unrelated pre-existing `test_ift_inference.py`
prompt-format assertion failed and was not credited.

### Local privacy regression — December 26, 2026

The message route emits fixed labels; the training session service,
annotation page and session page console still log raw error objects or session
data. The session API deadline test plus the six training session route suites
passed: 7 files, 70 passed, 1 skipped. The loopback-only telemetry canary
passed, and
`bash scripts/testing/run-coach-restore.sh` exited 0 on disposable PostgreSQL
(invalid journals, traffic-gate admission, restore replay, participant erasure,
unrelated-row preservation and faculty reassignment). See
[evidence/privacy-local-2026-12-26.json](evidence/privacy-local-2026-12-26.json).
Deployed telemetry and Neon PITR restore were verified on December 27 (see
[Deployed coach-serving canary — December 27, 2026](#deployed-coach-serving-canary--december-27-2026) and
[Neon retention evidence](evidence/neon-retention-2026-12-27.json));
production retention approval, provider-side WAL/PITR deletion guarantees and
institutional privacy review remain open; the privacy and operations gate is
not cleared.

### Attested-coach browser journey — December 26, 2026

The full trainee/faculty/unrelated browser journey passed against the real
pinned v32b candidate on a Thunder Compute L40 instance (`6sqal8w7`), with
release `63ab84a9e065d666738860d590458749e224a37a2175b8d59cb65356258c21e3`.
The listener served `/ready` with HTTP 204 and the matching
`X-Coach-Release` header before inference. The run used nonproduction Auth0
password-realm sign-in (`E2E_TEST_AUTH=0`), disposable local PostgreSQL/Redis,
and a loopback SSH tunnel; it did not use the deployed Cloudflare Worker path.

- Trainee: saved one synthetic message (201), requested feedback (200), and
  the rendered panel cited the exact persisted turn ID; reload and "Load saved
  feedback" restored the citation.
- Assigned faculty: GET 200 with the saved turn; POST 404.
- Unrelated user: GET/POST 404; unauthenticated and cookie-cleared GET 401.
- PostgreSQL confirmed exactly one completed `coach_result` citing the saved
  message with skill `reflect`.

Acceptance took 95.943 s; exit 0. Receipt
`planning/v32b-reconstruction/thunder-journey.iS65ZQ/journey-receipt.json`
SHA-256 `1046aa6206aa20b72cd2475ff793037f64aa99674e6fb92ae8a9f39a276a9b77`;
journey log SHA-256
`0df94814845589d5c56b2af8f7cfa058b95f086261cc44df43b8d023730e5a33`.
The instance was deleted and `tnr status --json` returned an empty list. See
`interactive_readiness.attested_journey` in [release.json](release.json) and
[evidence/attested-journey-2026-12-26.json](evidence/attested-journey-2026-12-26.json).
The `identity` gate is now recorded as `pass` for this candidate; this remains
a single loopback run with the reviewed exact transcript/answer allowlist and
does not prove arbitrary coaching, deployed identity, or independent
confirmation. The three remaining open gates are listed below.

### Deployed privacy canary — December 26, 2026

An isolated Cloudflare Worker (`pixelated-coach-privacy-1798316838`, version
`2f72a6c4-a8ad-4311-b16f-d5e4afa618aa`) with a separate Neon database, KV
namespace and Sentry project served the trainee session and message route.
The first deployment used the Neon owner role and failed closed in
`assertEhrApplicationRole()` with HTTP 500. The `DATABASE_URL` secret was
switched to the non-owner `pixelated_ehr_app` role with table grants; the
canary then passed:

- Auth0 sign-in 200, session GET 200, message POST 201; the isolated database
  held exactly one row with the same message id and content SHA-256, and a
  reload returned it.
- Malformed session UUID, empty/overlong/NUL/non-string content returned 400;
  unknown session and unsupported PUT returned 404; invalid token returned 401.
- Assigned faculty and unrelated users received 404 for session GET and
  message POST; unauthenticated session GET returned 401 and coach routes
  returned 404.
- The deployed `wrangler tail` stream contained no transcript canary, message
  id, bearer token, email, password, role name or `DATABASE_URL`; the session
  UUID appeared only in a router warning path and was redacted in request URLs.
  The log did include the isolated database endpoint host and database name
  from pool initialization. The Sentry canary project returned no issues or
  error events in the search window.
- Generation was disabled (coach 404) while the saved message remained
  readable, demonstrating route-level disable with saved work preserved.

This is an isolated canary, not the exact v32b release and not a production
rollout; it has no coach inference route or real model. Neon PITR restored the
canary message within the free-plan 6-hour history window, but the project has
no scheduled snapshots or backup schedule and a deleted probe row remained
recoverable from PITR history during that window. This December 26 canary was
later superseded for deployed rollback/timed disable, deployed PostgreSQL
server-log capture and deployed browser Replay by the December 27 deployed
coach-serving canary below and
[evidence/privacy-deployed-coach-2026-12-27.json](evidence/privacy-deployed-coach-2026-12-27.json):
rollback and roll-forward ran on the coach-serving release, Neon app-role
PostgreSQL error-log capture passed with no transcript leakage, and browser
Replay was verified intentionally disabled with no Replay integration. Institutional
retention approval and institutional privacy review remain unverified. See
[evidence/privacy-deployed-2026-12-26.json](evidence/privacy-deployed-2026-12-26.json),
[evidence/neon-retention-2026-12-27.json](evidence/neon-retention-2026-12-27.json)
and `interactive_readiness.deployed_privacy_canary` in
[release.json](release.json). The privacy and operations gate is not cleared.

### Rollback and timed-disable rehearsal — December 27, 2026

Two isolated rehearsals passed; neither was on a deployed release serving the
coach route.

- **Canary Worker rollback.** Rolling
  `pixelated-coach-privacy-1798316838` back to
  `6431e582-1e9b-4a68-9d76-c36d9070790a` completed in 6436 ms. That earlier
  version used the Neon owner role and failed closed in
  `assertEhrApplicationRole()` (3/3 session GET returned HTTP 500); the saved
  message remained in PostgreSQL with the same id and content SHA-256.
  Rolling forward to `2f72a6c4-a8ad-4311-b16f-d5e4afa618aa` completed in
  7519 ms; 3/3 session GET returned HTTP 200 with the message intact.
- **Real pinned v32b timed disable/restore.** On an isolated local Astro dev
  stack with disposable PostgreSQL, an HTTPS identity fixture and a loopback
  SSH tunnel to the real pinned v32b listener on Thunder Compute L40 (no stub
  inference, release
  `63ab84a9e065d666738860d590458749e224a37a2175b8d59cb65356258c21e3`), the
  first message POST returned 201, feedback returned 200 citing the persisted
  turn ID, and saved feedback read back 200. Stopping the listener made the
  coach route return 503 in 435 ms while saved messages stayed readable
  (2 messages, saved feedback preserved). Restarting restored the coach route
  to 200 in 28621 ms, citing the new turn; PostgreSQL held 3 messages and 2
  completed results. Startup listen was 36562 ms. The disposable database was
  dropped and the Thunder instance was deleted (`tnr status --json` returned
  `[]`).

Receipt
`planning/v32b-reconstruction/stop-rehearsal-real-2026-12-27.json` SHA-256
`45338e9fd25e83ab7bd32e39632286dc5e09479df356cec2a0a60c29a9d4f131`. See
[evidence/stop-restore-2026-12-27.json](evidence/stop-restore-2026-12-27.json)
and `interactive_readiness.stop_restore_rehearsal` in
[release.json](release.json). The deployed coach-serving canary below
supersedes this section for deployed rollback/timed-disable coverage, Neon
app-role PostgreSQL error-log capture and deployed browser Replay verification;
see [evidence/privacy-deployed-coach-2026-12-27.json](evidence/privacy-deployed-coach-2026-12-27.json).
The proposed five-minute stop target was met but is not formally ratified, and
institutional privacy review remains missing.

### Deployed coach-serving canary — December 27, 2026

The isolated canary Worker was redeployed to serve the production coach route
gated by `COACH_CANARY=1` (version
`85475e11-cd53-4305-bbb8-e6cc50d1ca6b`, tag `coach-canary-redirect-fix`) and
wired to the real pinned v32b listener (release
`63ab84a9e065d666738860d590458749e224a37a2175b8d59cb65356258c21e3`) through a
dedicated Cloudflare named tunnel and an isolated Thunder Compute L40
instance.

- **Deployed journey.** Session `…0016`: unauthenticated session/coach
  requests returned 401; trainee, faculty and unrelated sign-ins returned 200;
  trainee message POST returned 201 with id
  `9f0df233-c2b7-8336-944b-e09a47226c4a`; trainee coach POST returned 200 with
  `turn_id` equal to the saved message id and skill `reflect` (2767.6 ms);
  trainee and faculty coach GET returned 200; faculty POST and all unrelated
  routes returned 404; reload returned the one saved message. A second logged
  journey (`…0015`, message `d8e09779-4451-8c62-bf13-dcce86f95e71`) passed
  with a clean Worker tail scan (0 transcript, message-id, token, email,
  password, role or database-URL matches).
- **Deployed rollback and timed disable.** Rollback to pre-coach-route version
  `2f72a6c4-a8ad-4311-b16f-d5e4afa618aa` took 3012 ms; coach GET/POST returned
  404 while the saved message `04b11c61-cc6b-836c-8b6c-183bcc1850c2` stayed
  readable. Roll-forward to `85475e11-…` took 2821 ms; saved feedback returned
  200 in 358.2 ms without new inference, and second session `…0014` message
  POST 201 plus fresh coach POST 200 citing the new turn in 2556.4 ms.
- **Neon PostgreSQL logs.** Postgres telemetry was enabled on the isolated
  project; a fresh app-role (`pixelated_ehr_app`) error probe was captured at
  `2026-12-27T05:04:22.331693Z` (`sqlstate=[22012]`), with earlier captures at
  04:52:33Z and 04:48:53Z. A 7-day Neon log search for transcript text and
  message ids returned no records; Neon logs only allowlisted error classes
  with redacted names and no SQL statements.
- **Browser Replay.** Deployed bundle asset `page.Dpuzs5vC.js` (SHA-256
  `bce2828d…d538e1`) contains `replaysSessionSampleRate:0` and no
  `replayIntegration`. Playwright on deployed `/` and `/login` showed Sentry
  11.29.0 with both Replay sample rates 0 and no Replay integration, sending
  only session envelopes and zero replay envelopes; the authenticated
  `/training/session/…0016` page had no `window.__SENTRY__` and made zero
  Sentry requests. Replay is intentionally disabled by design.
- **Teardown.** The named and quick tunnels were stopped, Thunder instance
  `mhxerq1l` was deleted (`tnr status --json` returned `[]`), and the canary
  Worker was rolled back to disabled version `2f72a6c4-…`. Session `…0016`
  still returned 200 with the saved message, while coach GET/POST returned
  404.

See
[evidence/privacy-deployed-coach-2026-12-27.json](evidence/privacy-deployed-coach-2026-12-27.json)
and `interactive_readiness.deployed_coach_canary` in
[release.json](release.json). The deployed technical checks now pass. This evidence is v32b-era (release `63ab84a9…`)
and does not verify the v34 release. The gate closed on 2026-12-29 by founder records `retention-approval-2026-12-29`
and `operations-owners-2026-12-29`.

### Human gate records — closed December 29, 2026

Requests, blank templates, validators and the aggregate gate report are described in [GATES.md](GATES.md); all records
are pre-pinned to release `d63dd0a1ad716382eafba3be01a965c0a366ab18cba9208f5aa31266b0435b2b`.

- **Deployed privacy and operations (Privacy + SRE):** deployed coach-serving canary passed the real pinned v32b
  journey, role/tenant isolation, rollback and timed disable, Worker tail scan, Neon app-role PostgreSQL error log
  capture with no transcript leakage, and deployed browser Replay verification (intentionally disabled). Canary
  resources were removed after evidence capture on December 27: Worker `pixelated-coach-privacy-1798316838`, Neon
  database `coach_privacy_1798316500_48001`, both canary KV namespaces, DNS CNAME `coach-canary.pixelatedempathy.com`,
  named tunnel `coach-canary-179834`, Sentry project `coach-privacy-canary`, tunnel credentials, the private Thunder
  canary directory, repo-root Thunder SSH keys and `/tmp` secret artifacts are deleted. The retention posture was
  approved by founder self-attestation (accept_6h_pitr_no_scheduled_backups, record `retention-approval-2026-12-29`) and
  the alert recipient, incident owner and backup were assigned by record `operations-owners-2026-12-29`; the gate is
  closed. Blank records and validators: [retention-approval.template.json](retention-approval.template.json) /
  `scripts/testing/coach-retention-approval.py` (18 tests) and
  [operations-owners.template.json](operations-owners.template.json) / `scripts/testing/coach-operations-owners.py` (13
  tests). See [evidence/privacy-deployed-coach-2026-12-27.json](evidence/privacy-deployed-coach-2026-12-27.json) and
  [evidence/neon-retention-2026-12-27.json](evidence/neon-retention-2026-12-27.json). Those deployed evidence files are
  v32b-era and do not verify v34.
- **Fresh independent confirmation — self-attested (Founder):** closed December 29, 2026 by the founder's recorded
  self-attestation (confirmation-self-attestation-2026-12-29), per the governance change of the same date: the gate
  accepts the founder's written attestation in place of the signed independent protocol, custodian packet run, blinded
  reviewers and adjudicator, and the record explicitly states no independent clinical confirmation was performed. The
  independent-confirmation machinery remains available for any future release. Blank record:
  [confirmation-self-attestation.template.json](confirmation-self-attestation.template.json).
- **Written stage-specific authorization (Founder):** closed December 29, 2026 by the founder's recorded decision
  (authorization-decision-2026-12-29): approve, stage allowlisted_pilot_cohort, exposure window 2026-12-28 to 2027-01-25
  UTC, disable authorities Tailor Maines (primary) and Paige Taylor (backup). Authorizes only the named stage — not
  expansion, public traffic, clinical use, patient simulation, booking, or weight distribution. Request and validator:
  [AUTHORIZATION.md](AUTHORIZATION.md), [authorization-decision.template.json](authorization-decision.template.json),
  `scripts/testing/coach-authorization.py` (19 validator tests).

### Activation — December 29, 2026

All four human gates were closed by founder records on 2026-12-29. `external_interactive` is recorded as **GO for the
allowlisted pilot cohort stage only** in [release.json](release.json): window 2026-12-28 to 2027-01-25 UTC, one
faculty-led training program, 5-10 trainees, 3-5 practice scenarios, training transcripts only, no patient records.
Signed records (retention approval, operations owners, confirmation self-attestation, authorization decision) are held
privately outside Git per the no-signed-records rule; the ledger and this file record their decision IDs and content.
Those records close the allowlisted-cohort stage only; they do not replace the planning register
(`planning/pilot-readiness-2026-11-04/LAUNCH_DECISIONS.md`), which remains **NO-GO for enrollment, customer launch, and
broader production** with its gates and owner decisions still open. No launch-ready or efficacy claim is made. With the
private signed records supplied, the aggregate report returns `closed: [privacy, confirmation, authorization]`,
`open: []`; without them it reports the gates open. The 109-test gate and policy suite passes against the activated
ledger. Broader production remains NO-GO pending separate post-pilot review.

Validate any completed private records and print the aggregate gate state with the following
command (9 aggregator tests); a valid record only confirms the written decision's schema, it
does not close the gate or change the ledger.

```bash
python scripts/testing/coach-open-gates.py --ledger docs/production-ready/release.json --retention ... --owners ... --attestation ... --authorization ...
```
