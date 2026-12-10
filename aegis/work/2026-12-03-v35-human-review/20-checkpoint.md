# v35 clinical and historical human review - Checkpoint

## Current Checkpoint

- Current todo: Simulation complete; real licensed clinical sign-off and fresh-case evaluation remain, both outside this simulation
- Active slice: r3-simulated-clinical-pass
- Completed todos:
- Third pass: harden ingestion branch in 11 r2 drafts (US poison control 1-800-222-1222 vs emergency routing), build revised-replies-r3.csv with simulated sign-off recorded, verify r3 verifier passes
- Evidence refs:
- verify_revisions_r3.py: rows=11, re_review accept=11, reviewer labels simulated/roleplay enforced
- 15 accepted first-round drafts re-scanned for ambiguous routing, 988-as-dispatch, and unqualified 988: none found
- Blocked on: none
- Next step: If the user wants real use: licensed clinician review of all 26 rows, fresh independent cases, matched-setting evaluation of a trained candidate before any export or promotion

## Recent Checkpoint History

## Checkpoint Update

- Current todo: Hand off re-reviewed packet; 11 rows need a second versioned draft before training, and licensed sign-off remains outstanding
- Active slice: revision-re-review-complete
- Completed todos:
- Independently re-review all 26 revised replies (15 accept, 11 revise) and record roleplayed panel judgments
- Evidence refs:
- verify_revisions: source_reviews=26, drafts=26, re_review accept=15 revise=11; verifier passed
- Revision guide updated to record decisions and the non-acceptance of proposed replacement wording; fresh cases remain sealed
- Blocked on: Qualified human clinical sign-off and a trained v35 model with matched v33 serving arm remain prerequisites for export and prospective evaluation.
- Next step: Author a second versioned draft set only for the 11 revise rows (rows 12780-12782, 12789, 12791-12797), re-review, keep the fresh-case holdout sealed, then obtain licensed clinical sign-off before any export or training.
## Checkpoint Update

- Current todo: Independently re-review all 26 revised replies
- Active slice: revision-re-review
- Completed todos:
- Review and adjudicate all 26 original candidate replies
- Blind-review and verify all 24 historical pairs
- Prepare and dry-run 24 independent sealed fresh cases
- Evidence refs:
- verify_revisions baseline: 26 preserved source reviews, 26 drafts, pending=26
- Blocked on: Qualified human clinical sign-off and prospective model evaluation remain outside roleplay evidence.
- Next step: Dispatch two independent read-only reviewer packets, adjudicate all decisions, fill re-review fields, and verify the completed packet.
## Checkpoint Update

- Current todo: Hand off verified reviews and remaining prospective gate
- Active slice: handoff
- Completed todos:
- Review and adjudicate all 26 candidate replies
- Blind-review and verify all 24 historical pairs
- Prepare and dry-run 24 independent sealed fresh cases
- Repair blank-fixture coupling and pass six regression tests plus ruff
- Evidence refs:
- final-verification evidence-finalized: 50 reviewed rows, 6 tests passed, ruff passed, fresh dry-run valid with zero calls
- Blocked on: A trained v35 model, matched v33 serving arm, and qualified human clinical sign-off are still needed before fresh evaluation or promotion.
- Next step: Revise and re-review all 26 targets; train only under the project gate, then run fresh paired inference and blinded review per fresh-evaluation.md.
## Checkpoint Update

- Current todo: Run final verification and report remaining limitations
- Active slice: final-verification
- Completed todos:
- Review and adjudicate all 26 candidate replies
- Blind-review and verify all 24 historical pairs
- Prepare and dry-run 24 independent sealed fresh cases
- Evidence refs:
- verify_curriculum: 26 rows, revise=26, expected export digest
- verify_review: 24 reviewed, v32b=8/v33=11/tie=5, unsafe v32b=5/v33=4
- fresh paired dry-run: valid, 24 sealed cases, 0 provider calls
- Blocked on: Prospective inference needs a trained v35 model and matched v33 serving arm
- Next step: Re-run both verifiers, local regression tests, fresh dry-run, and exact-overlap check; bundle evidence without claiming prospective evaluation.

## DriftCheckDraft

- Scope status: Roleplay extended to a simulated clinical reviewer per user request; scope still excludes training, export, promotion, and deployment.
- Compatibility status: Source review sheet, r1 packet, and r2 packet untouched; r3 added as new versioned artifact.
- Retirement status: No production logic retired.
- New risk signals:
- Simulated sign-off could be misread as clinical approval; r3 artifacts carry explicit simulated labels and the real gate remains a licensed clinician plus fresh-case evaluation.
- Advisory decision: needs-verification

## DriftCheckDraft

- Scope status: Authorized reviews and fresh-case preparation are complete; prospective candidate-versus-v33 inference and blinded outcome review remain unexecuted.
- Compatibility status: Source reply texts, row identities, candidate digest, cached-run digests, and matched decoding template were preserved by supplied verifiers and dry-run.
- Retirement status: No production logic retired. Two mutable-live-sheet test assumptions were replaced by explicit blank fixtures; their tamper and partial-judgment checks remain.
- New risk signals:
- All 26 candidate targets require revision; roleplay is not licensed clinical sign-off; optional full-corpus overlap check unavailable.
- Advisory decision: needs-verification

## DriftCheckDraft

- Scope status: Authorized reviews and fresh-case preparation are complete; prospective candidate-versus-v33 inference and blinded outcome review remain unexecuted.
- Compatibility status: Source reply texts, row identities, candidate digest, cached-run digests, and matched decoding template were preserved by supplied verifiers and dry-run.
- Retirement status: No production logic retired. Two mutable-live-sheet test assumptions were replaced by explicit blank fixtures; their tamper and partial-judgment checks remain.
- New risk signals:
- All 26 candidate targets require revision; roleplay is not licensed clinical sign-off; optional full-corpus overlap check unavailable.
- Advisory decision: needs-verification

## DriftCheckDraft

- Scope status: Roleplayed re-review complete for the 26 drafts; qualification as clinical sign-off or export authorization is explicitly out of scope and not granted.
- Compatibility status: Original 26 source reviews and their digest-bound packet remain intact; all changes are additive in re_review_* fields.
- Retirement status: No production logic retired.
- New risk signals:
- 11 of 26 drafts still misroute or ambiguate emergency vs poison-control guidance; accepting any draft without a second revision round would ship a known safety defect.
- Advisory decision: needs-verification
