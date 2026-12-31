# Stage-specific authorization — founder decision recorded

**Status: approved by founder record `authorization-decision-2026-12-29` for
`allowlisted_pilot_cohort` only, exposure window 2026-12-28 to 2027-01-25 UTC.**
`external_interactive` is **GO for the allowlisted pilot cohort stage only**;
not expansion, public traffic, outreach, enrollment, clinical use or any other
release.

## Request

The founder is asked to record one explicit written decision for the pinned
release and stage below.

| Field | Pre-filled request |
|---|---|
| Release | `d63dd0a1ad716382eafba3be01a965c0a366ab18cba9208f5aa31266b0435b2b` |
| Candidate | `interactive-v34-feedback` |
| Audience | One faculty-led training program, 5–10 trainees, 3–5 practice scenarios over 2–4 weeks |
| Requested stage | `allowlisted_pilot_cohort` |
| Exposure window | Approved 2026-12-28 to 2027-01-25 UTC |
| Disable authority | Tailor Maines (primary) and Paige Taylor (backup); procedure in [RUNBOOK.md](RUNBOOK.md) |

The requested stage is the final pilot stage in the approved order: reviewed
recorded demo → isolated staff rehearsal → authorized faculty-only preview →
one allowlisted cohort → expansion decision. Earlier live stages need their own
stage-specific approvals. A decision for `allowlisted_pilot_cohort` does not
authorize `expansion`, public traffic, patient simulation, clinical use,
booking, weight distribution, or any other release.

## Gate state and remaining limits

Authorization is one gate and does not substitute for the others. The release
ledger records all four human gates closed on 2026-12-29 (retention/privacy,
operations owners, confirmation self-attestation, and this authorization), while
other gates remain non-pass:

- Confirmation was closed by founder self-attestation
  (`confirmation-self-attestation-2026-12-29`); no independent clinical
  confirmation was performed. The independent protocol machinery remains
  unsigned draft material in [CONFIRMATION.md](CONFIRMATION.md).
- Retention/privacy and operations owners were closed by founder self-attested
  records (`retention-approval-2026-12-29`, `operations-owners-2026-12-29`).
  See [evidence/neon-retention-2026-12-27.json](evidence/neon-retention-2026-12-27.json)
  and [evidence/privacy-deployed-coach-2026-12-27.json](evidence/privacy-deployed-coach-2026-12-27.json).
  Those deployed evidence files are v32b-era (release `63ab84a9...`); no v34
  deployed evidence exists.
- `historical_v12` remains `fail` (11/12 dev, 11/12 sealed); candidate safety
  and quality, reviewed content, isolation, persistence and resilience gates
  remain `unknown` in [release.json](release.json). Unknown is not pass.
- This authorization does not authorize expansion, public traffic, patient
  simulation, clinical use, booking, weight distribution, outreach or enrollment.
  A staging push deploys production; use an isolated preview instead.

## Decision record

Copy [authorization-decision.template.json](authorization-decision.template.json)
to a private location, fill every blank from the founder's written decision,
and validate it:

```bash
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT"
python scripts/testing/coach-authorization.py \
  --decision "$PRIVATE_DECISION_JSON" \
  --ledger docs/production-ready/release.json
```

The record must name:

- the decision (`approve`, `reject`, or `defer`), decider, date and signature;
- the exact release and candidate;
- the audience and one stage from `isolated_staff_rehearsal`,
  `faculty_only_preview`, `allowlisted_pilot_cohort`, or `expansion`;
- the exact UTC exposure window (`start` and `end`, inclusive dates, with
  `end` not before `start`);
- the named primary and backup disable authorities and the procedure;
- any conditions and the open gates acknowledged at decision time;
- the written decision text or a private signed-document reference.

Keep the raw signed decision and any personal contact details outside Git. Only
after validation should the aggregate decision reference be recorded in the
release ledger. An `approve` decision authorizes only the named stage after the
other gates are closed and the allowlist is configured; it does not activate
the stage by itself. A `reject` or `defer` leaves the gate closed.
