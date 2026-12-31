# Human gate records — requests, templates and validators

**Status: all four human gates closed December 29, 2026; `external_interactive` is GO for the allowlisted pilot cohort stage only (window 2026-12-28 to 2027-01-25 UTC per the founder's recorded decision); not expansion, not public traffic.**
The technical evidence is recorded in [release.json](release.json) and
[STATUS.md](STATUS.md). Each gate closes on a named person's written decision
recorded against the blank template in this directory and the validator in
`scripts/testing/`; a validated record is a schema check of that written
decision, not evidence that the gate is closed. The ledger `gates.*.state` is
updated separately only after the human evidence exists.

| Gate | Owner | Template | Validator | Validator tests |
|---|---|---|---|---|
| Institutional retention/privacy approval | Privacy/security reviewer | `retention-approval.template.json` | `scripts/testing/coach-retention-approval.py` | 18 |
| Alert recipient and incident owner | Founder or operations | `operations-owners.template.json` | `scripts/testing/coach-operations-owners.py` | 13 |
| Confirmation gate (self-attested) | Founder self-attestation | `confirmation-self-attestation.template.json` | `scripts/testing/coach-confirmation-self-attestation.py` | 13 |
| Stage-specific authorization | Founder | `authorization-decision.template.json` | `scripts/testing/coach-authorization.py` | 19 |

Every template is pre-pinned to release
`d63dd0a1ad716382eafba3be01a965c0a366ab18cba9208f5aa31266b0435b2b` and
candidate `interactive-v34-feedback`. Copy a template to a private location
outside Git before filling it. Do not commit signed decisions, personal contact
details, or signatures; record only the aggregate reference and date in the
release ledger.

## 1. Institutional retention and privacy approval

Closed December 29, 2026 by record `retention-approval-2026-12-29` (founder
self-attestation as project owner: approve, accept_6h_pitr posture). For any
future release, fill `retention-approval.template.json` from the reviewer's
written decision. The record must name the reviewer and institution, choose
`approve`, `conditional`, or `reject`, and pick a retention posture:
`accept_6h_pitr_no_scheduled_backups`, `require_plan_upgrade`, or `other`.
`approve` requires the measured 6-hour PITR/no-snapshot posture; `conditional`
requires at least one condition; `scope` must stay limited to the pilot and
training transcripts; no patient records; `acknowledged_evidence` must list both
`docs/production-ready/evidence/neon-retention-2026-12-27.json` and
`docs/production-ready/evidence/privacy-deployed-coach-2026-12-27.json`.

```bash
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT"
python scripts/testing/coach-retention-approval.py \
  --decision "$PRIVATE_RETENTION_APPROVAL_JSON"
```

## 2. Alert recipient and incident owner

Closed December 29, 2026 by record `operations-owners-2026-12-29` (named alert
recipient, incident owner and backup with contact routes). For any future
release, fill `operations-owners.template.json`. It must name three distinct people
(`alert_recipient`, `incident_owner`, `backup`), each with name, role and a
contact route, plus the escalation path, the assigning person, date, scope
limited to the pilot and synthetic transcripts, written decision and signature.

```bash
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT"
python scripts/testing/coach-operations-owners.py \
  --record "$PRIVATE_OPERATIONS_OWNERS_JSON"
```

## 3. Confirmation gate — self-attested (governance change, December 27, 2026)

Per the founder's recorded decision of December 27, 2026, this gate is
**self-attested**: it no longer requires the independent clinical lead and
methodologist signatures, custodian packet run, blinded reviewers or
adjudicator described in [CONFIRMATION.md](CONFIRMATION.md). The gate closes
when the founder records a written self-attestation accepting the candidate
for the pilot scope without independent clinical confirmation. That
attestation must name the founder, the date, the release and candidate, and
state explicitly that no independent confirmation was performed.

The protocol machinery (`confirmation-protocol.template.json`,
`scripts/testing/coach-confirmation-protocol.py`, the packet builder) remains
available and unchanged for any future release that returns to independent
confirmation. The self-attestation record validates with
`scripts/testing/coach-confirmation-self-attestation.py`, and
`scripts/testing/coach-open-gates.py --attestation` reports the gate closed
only when a valid self-attestation exists and `gates.confirmation.state` is
already `pass`; it does not update the ledger (the independent-protocol record
is still accepted).

```bash
# ledger update is manual, as designed: set gates.confirmation.state to pass
# only after the founder's signed self-attestation record exists, with the
# aggregate reference and date.
```

## 4. Stage-specific authorization

Closed December 29, 2026 by record `authorization-decision-2026-12-29`
(founder: approve, allowlisted_pilot_cohort, window 2026-12-28 to 2027-01-25
UTC, disable authorities named). For any future release, see
[AUTHORIZATION.md](AUTHORIZATION.md) for the request, preconditions and
fields; validate with:

```bash
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT"
python scripts/testing/coach-authorization.py \
  --decision "$PRIVATE_DECISION_JSON" \
  --ledger docs/production-ready/release.json
```

## Aggregate report

Run the aggregator to see which records are missing, rejected or valid against
the current ledger and what remains for each gate. Omit an argument when that
record does not exist yet:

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

The report never closes a gate by itself. A gate closes only when its human
evidence is complete and the corresponding `gates.*.state` in
[release.json](release.json) is set to `pass` with the aggregate reference. Any
change to release, artifacts, policy, runtime or content invalidates the
affected records and requires revalidation.
