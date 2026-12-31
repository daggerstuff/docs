# Human actions needed — v34 coach gates

Rewritten 2026-12-29 after re-reading the repo and the private gate-records
directory. The ready-to-send prompt is first; the detailed field rules and
validation commands follow.

---

## Ready-to-send prompt

> **Pixelated Empathy — v34 coach pilot: confirm records and authorize the deployed rehearsal**
>
> Release under review: `interactive-v34-feedback`, release SHA-256
> `d63dd0a1ad716382eafba3be01a965c0a366ab18cba9208f5aa31266b0435b2b`.
> Scope: one faculty-led training program, 5–10 trainees, 3–5 practice
> scenarios over 2–4 weeks, training transcripts only; no patient records. The release ledger
> records GO for the **allowlisted pilot cohort** stage only (exposure window
> 2026-12-28 to 2027-01-25 UTC). No expansion, public traffic, clinical use,
> outreach or enrollment is authorized.
>
> Four gate records already exist in
> `/home/vivi/coach-gate-records-2026-12-27/` and each passes its validator:
> `retention-approval.json`, `operations-owners.json`,
> `confirmation-self-attestation.json`, `authorization-decision.json`. Run
> against those four files, the aggregator reports all three gates `closed`.
>
> **But that directory's `README.md` (dated 2026-12-27) still says everything
> except the README is an AI simulation and not human evidence.** The four
> records were rewritten on 2026-12-29 with real names and signatures; the
> README was not updated. So the repo currently has two conflicting claims
> about the same files. What is needed from the humans:
>
> 1. **Confirm the four records are real signed decisions**, or replace them
>    with real ones. If they are real, update the directory README so the
>    simulation label no longer covers them (the Dec 27 simulated artifacts —
>    `families.json`, `outputs.json`, `packet/`, the protocol draft — remain
>    simulations).
> 2. **Confirm the named people accepted their roles and contact routes**:
>    Brian Martin (alert recipient, brian@pixelated.love), Kayla Jones
>    (incident owner, kayla@pixelated.love), Bailee Crawford (backup,
>    bailee@pixelated.love), escalation to founder Chad Coburn
>    (chad@pixelated.love) after 4 hours.
> 3. **Decide whether founder self-attestation is the final retention/privacy
>    approval** (the 2026-12-29 record is signed by Chad Coburn as founder and
>    project owner, with no separate institution), or whether an actual
>    institutional privacy/security reviewer must sign a new record.
> 4. **Fix two record inconsistencies**:
>    - `authorization-decision.json` names primary disable authority
>      **"Tailer Maines"**; `release.json` and `AUTHORIZATION.md` say
>      **"Tailor Maines"**. Pick one spelling and update the other.
>    - `authorization-decision.json` → `acknowledged_open_gates` still lists
>      the three gates as open, though the same-day records close them.
>      Reword or clear it.
> 5. **Authorize the v34 deployed-coach rehearsal** (fresh v34 canary Worker
>    serving the coach route, GPU-backed upstream, rollback and timed-disable,
>    deployed PostgreSQL server-log capture, deployed browser Replay check).
>    This spends Thunder GPU credits and changes Cloudflare and Neon
>    resources; the assistant can run it once authorized. Also name who will
>    be on call for the disable/rollback during the run.
> 6. **If independent confirmation is wanted instead of self-attestation**:
>    supply a signed clinical protocol (124 families / 248 outputs, not 60),
>    frozen unseen scenario families, two independent blinded reviewers, and
>    a distinct adjudicator — see `CONFIRMATION.md`.
>
> Return the confirmed/corrected record paths and the rehearsal go-ahead.
> Keep signed records private outside Git; do not commit names, contacts or
> signatures.

---

## Current state (verified 2026-12-29)

- Ledger `docs/production-ready/release.json`: `external_interactive: GO`;
  `gates.authorization.state: pass`, `gates.rights_privacy.state: pass`,
  `gates.confirmation.state: pass`. Record IDs recorded there:
  `retention-approval-2026-12-29`, `operations-owners-2026-12-29`,
  `confirmation-self-attestation-2026-12-29`,
  `authorization-decision-2026-12-29`.
- The four files in `/home/vivi/coach-gate-records-2026-12-27/` validate
  individually (`retention_approval_record_valid`,
  `operations_owners_record_valid`, `confirmation_self_attestation_valid`,
  `authorization_record_valid`). With all four paths the aggregator returns
  `closed: ["privacy", "confirmation", "authorization"]`, `open: []`.
  With no record paths it still returns `closed: []`,
  `open: ["privacy", "confirmation", "authorization"]`.
- **Provenance conflict:** `/home/vivi/coach-gate-records-2026-12-27/README.md`
  (mtime 2026-12-27) declares everything except itself an AI simulation
  generated 2026-12-27, "not human evidence", with no human behind any
  record. The four record JSONs have mtime 2026-12-29 13:51 and carry real
  names and `signature: "Chad Coburn, 2026-12-29"`. The README's table still
  references `*.sim.json` names that no longer exist. This contradiction must
  be resolved by the humans before the records count as evidence.
- Record contents:
  - Retention: `approve`, posture `accept_6h_pitr_no_scheduled_backups`,
    reviewer `Chad Coburn`, role `founder, self-attested as project owner (no
    separate institution)`, institution `Pixelated Empathy`.
  - Operations: assigned by Chad Coburn (founder); Brian Martin alert
    recipient, Kayla Jones incident owner, Bailee Crawford backup; all three
    `@pixelated.love`; escalation to founder after 4 hours.
  - Confirmation: founder self-attestation; `no_independent_confirmation_performed:
    "true"`; `protocol_signed: false`; unsigned draft only.
  - Authorization: `approve`, `allowlisted_pilot_cohort`, window 2026-12-28 →
    2027-01-25 UTC, disable primary `Tailer Maines`, backup `Paige Taylor`.
    `acknowledged_open_gates` still names the three gates.
- **Deployed evidence is still v32b-era.** All seven JSON files under
  `docs/production-ready/evidence/` carry `evidence_scope` naming release
  `63ab84a9…` / candidate `interactive-thunder-cuda-v2` and say they do not
  verify v34. No v34 deployed evidence exists, despite
  `deployed_verified: true` in the ledger.
- The self-attestation `basis` cites loopback journey, identity, isolation,
  rollback and timed-disable rehearsals that are v32b-era.
- `historical_v12` is `fail` (11/12 dev, 11/12 sealed); `candidate`,
  `content`, `isolation`, `persistence`, `resilience` remain `unknown`.
  Unknown is not pass.

## What each human must provide

Copy the relevant template to a private location, fill it, keep it out of Git.
Every field listed is required and non-blank; every `date` is a non-future
`YYYY-MM-DD`; every `*_id` is 1–64 characters of `[A-Za-z0-9._-]`.

### 1. Retention and privacy approval (`retention-approval.template.json`)

Who signs: an institutional privacy/security reviewer. The current record is
founder self-attested as project owner; a real institutional signer is the
human item still outstanding for institutional approval.

Fields (exact set): `schema`, `decision_id`, `date`, `reviewer_name`,
`reviewer_role`, `institution`, `release`, `candidate`, `decision`,
`retention_posture`, `scope`, `conditions`, `deletion_handling`,
`acknowledged_evidence`, `written_decision`, `signature`.

Rules enforced by `scripts/testing/coach-retention-approval.py`:

- `schema` = `pixelated-coach-retention-approval-v1`.
- `release` = `d63dd0a1ad716382eafba3be01a965c0a366ab18cba9208f5aa31266b0435b2b`;
  `candidate` = `interactive-v34-feedback`.
- `decision` ∈ {`approve`, `conditional`, `reject`}.
- `retention_posture` ∈ {`accept_6h_pitr_no_scheduled_backups`,
  `require_plan_upgrade`, `other`}. `approve` requires
  `accept_6h_pitr_no_scheduled_backups`; `conditional` requires at least one
  non-empty `conditions` entry.
- `scope` must read exactly: `allowlisted pilot cohort: training transcripts
  only, 5-10 trainees, 3-5 practice scenarios over 2-4 weeks; no patient records`.
- `acknowledged_evidence` must include both
  `docs/production-ready/evidence/neon-retention-2026-12-27.json` and
  `docs/production-ready/evidence/privacy-deployed-coach-2026-12-27.json`.
- `written_decision` and `signature` non-empty.

Validate:

```bash
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT"
python scripts/testing/coach-retention-approval.py \
  --decision "$PRIVATE_RETENTION_APPROVAL_JSON"
```

### 2. Alert recipient, incident owner and backup (`operations-owners.template.json`)

Who assigns: founder, operations, or platform operator.

Fields (exact set): `schema`, `assignment_id`, `date`, `assigned_by`,
`assigned_by_role`, `release`, `candidate`, `scope`, `alert_recipient`,
`incident_owner`, `backup`, `escalation`, `written_decision`, `signature`.

Rules enforced by `scripts/testing/coach-operations-owners.py`:

- `schema` = `pixelated-coach-operations-owners-v1`.
- `release`/`candidate` as above.
- `scope` must read exactly: `allowlisted pilot cohort: synthetic transcripts
  only`.
- `assigned_by_role` ∈ {`founder`, `operations`, `platform operator`}.
- `alert_recipient`, `incident_owner`, `backup` each have exactly `name`,
  `role`, `contact_route`, all non-empty.
- `backup.name` must differ from both `alert_recipient.name` and
  `incident_owner.name`.
- `escalation`, `written_decision`, `signature` non-empty.

Validate:

```bash
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT"
python scripts/testing/coach-operations-owners.py \
  --record "$PRIVATE_OPERATIONS_OWNERS_JSON"
```

### 3. Confirmation self-attestation (`confirmation-self-attestation.template.json`)

Who signs: the founder.

Fields (exact set): `schema`, `attestation_id`, `date`, `attestor_name`,
`attestor_role`, `release`, `candidate`, `scope`, `basis`,
`no_independent_confirmation_performed`, `written_attestation`, `signature`.

Rules enforced by `scripts/testing/coach-confirmation-self-attestation.py`:

- `schema` = `pixelated-coach-confirmation-self-attestation-v1`.
- `attestor_role` = `founder` (case-insensitive).
- `release`/`candidate` as above.
- `scope` must contain `pilot` and `synthetic`.
- `no_independent_confirmation_performed` must be the string `true`.
- `basis`, `written_attestation`, `signature` non-empty.

Validate:

```bash
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT"
python scripts/testing/coach-confirmation-self-attestation.py \
  --attestation "$PRIVATE_CONFIRMATION_SELF_ATTESTATION_JSON"
```

Independent-confirmation alternative (only if returning to that path):
clinical lead and methodologist signatures, signed protocol, frozen unseen
families, custodian packet run, two blinded reviewers and a distinct
adjudicator — see `CONFIRMATION.md` and `confirmation-protocol.template.json`.

### 4. Stage-specific authorization (`authorization-decision.template.json`)

Who signs: the founder.

Fields (exact set): `schema`, `decision_id`, `date`, `decider_name`,
`decider_role`, `decision`, `release`, `candidate`, `audience`, `stage`,
`exposure_window`, `disable_authority`, `conditions`,
`acknowledged_open_gates`, `written_decision`, `signature`.

Rules enforced by `scripts/testing/coach-authorization.py`:

- `schema` = `pixelated-coach-authorization-v1`.
- `decider_role` = `founder` (case-insensitive).
- `release`/`candidate` as above.
- `decision` ∈ {`approve`, `reject`, `defer`}.
- `stage` ∈ {`isolated_staff_rehearsal`, `faculty_only_preview`,
  `allowlisted_pilot_cohort`, `expansion`}.
- `exposure_window.start` = `2026-12-28`, `.end` = `2027-01-25`,
  `.timezone` = `UTC` (these dates are hard-coded in the validator for the
  current authorized window).
- `disable_authority.primary` and `.backup` must be non-empty and different
  people; `.procedure` non-empty. Current record names `Tailer Maines`
  (primary) and `Paige Taylor` (backup); the ledger and `AUTHORIZATION.md`
  spell it `Tailor Maines`.
- `conditions` and `acknowledged_open_gates` are lists of non-empty strings.
- `written_decision` and `signature` non-empty.
- NO-GO latch: while the ledger is `GO`, the validator accepts only a
  decision whose `decision_id` is already transcribed in
  `release.json` → `gates.authorization.decision_reference` (currently
  `authorization-decision-2026-12-29`). A brand-new decision ID fails until
  that ledger reference is updated to name it.

Validate:

```bash
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT"
python scripts/testing/coach-authorization.py \
  --decision "$PRIVATE_DECISION_JSON" \
  --ledger docs/production-ready/release.json
```

## After the records are supplied or corrected

Run the aggregator with all four paths:

```bash
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT"
python scripts/testing/coach-open-gates.py \
  --ledger docs/production-ready/release.json \
  --retention "$PRIVATE_RETENTION_APPROVAL_JSON" \
  --owners "$PRIVATE_OPERATIONS_OWNERS_JSON" \
  --attestation "$PRIVATE_CONFIRMATION_SELF_ATTESTATION_JSON" \
  --authorization "$PRIVATE_DECISION_JSON"
```

Expected with valid records and the current ledger: all three gates `closed`,
`open: []`. The aggregator is a schema check only; it does not make the
decision or close a gate by itself, and it does not read the directory
README.

## Non-record human items

- **Resolve the records-directory README.** Confirm the four 2026-12-29
  records are real human decisions and correct the README, or discard them
  as simulation and supply real ones.
- **Institutional retention/privacy approval** from an actual institutional
  reviewer (the 2026-12-29 record is a founder self-attestation as project
  owner).
- **Acceptance by the named operations people** — Brian Martin, Kayla Jones,
  Bailee Crawford — with real contact routes and an escalation path.
- **v34 deployed-coach rehearsal authorization** — fresh v34 canary Worker
  serving the coach route, GPU-backed upstream, rollback and timed-disable,
  deployed PostgreSQL server-log capture, deployed browser Replay check.
  Requires explicit go-ahead because it spends Thunder GPU credits and changes
  Cloudflare and Neon resources. Existing deployed evidence is v32b-era only.
- **Correct the two record inconsistencies** — `Tailer` vs `Tailor Maines`,
  and the stale `acknowledged_open_gates` list.
