# Stage-specific authorization request — draft, unsigned

**Status: pending founder decision.** No interactive stage is authorized.
`external_interactive` remains **NO-GO**. This request does not close any other
gate, activate a deployment, authorize outreach or enrollment, or authorize
public traffic.

## Request

The founder is asked to record one explicit written decision for the pinned
release and stage below.

| Field | Pre-filled request |
|---|---|
| Release | `63ab84a9e065d666738860d590458749e224a37a2175b8d59cb65356258c21e3` |
| Candidate | `interactive-thunder-cuda-v2` |
| Audience | One faculty-led training program, 5–10 trainees, 3–5 fictional scenarios over 2–4 weeks |
| Requested stage | `allowlisted_pilot_cohort` |
| Exposure window | Proposed 2–4 weeks from authorized activation; exact UTC start and end required in the decision record |
| Disable authority | Named primary and backup platform operators supplied by the founder; procedure in [RUNBOOK.md](RUNBOOK.md) |

The requested stage is the final pilot stage in the approved order: reviewed
recorded demo → isolated staff rehearsal → authorized faculty-only preview →
one allowlisted cohort → expansion decision. Earlier live stages need their own
stage-specific approvals. A decision for `allowlisted_pilot_cohort` does not
authorize `expansion`, public traffic, patient simulation, clinical use,
booking, weight distribution, or any other release.

## Preconditions still open

Authorization is one gate and does not substitute for the others. The release
ledger currently records:

- Fresh independent confirmation: unknown; requires a signed protocol, frozen
  unseen scenario families, two independent blinded reviewers, and a distinct
  adjudicator per [CONFIRMATION.md](CONFIRMATION.md).
- Institutional privacy and retention approval, plus a named alert recipient
  and incident owner: not obtained. See
  [evidence/neon-retention-2026-12-27.json](evidence/neon-retention-2026-12-27.json)
  and [evidence/privacy-deployed-coach-2026-12-27.json](evidence/privacy-deployed-coach-2026-12-27.json).
- Candidate safety/quality, reviewed content, isolation and persistence gates:
  see `gates` in [release.json](release.json). Unknown is not pass.
- No live preview, cohort enrollment, outreach, production promotion, or public
  traffic is authorized by this request. A staging push deploys production; use
  an isolated preview instead.

## Decision record

Copy [authorization-decision.template.json](authorization-decision.template.json)
to a private location, fill every blank from the founder's written decision,
and validate it:

```bash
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
