# Pilot scenarios and rubric — synthetic training catalog

**Status:** authored synthetic training catalog `2.0.0` with rubric version `2026.12.1`, stored in
`apps/web/src/data/scenarios/catalog.v2.json`. The catalog carries a recorded synthetic-training-content approval for
the pilot-truth trainee journey (`approvedBy: "pilot-truth synthetic training content owner"`,
`approvedAt: "2026-12-29T00:00:00.000Z"`). This is not faculty or clinical approval for a live pilot and is not launch
authorization. `planning/pilot-readiness-2026-11-04/LAUNCH_DECISIONS.md` remains **NO-GO** for enrollment and customer
launch, and L06 (Scenarios and rubric, Faculty/clinical education) remains **OWNER DECISION**.

## Catalog scope and disclaimer

- Artifact: `apps/web/src/data/scenarios/catalog.v2.json` (`schemaVersion: 2`).
- `contentClass`: `synthetic-training-only`; `clinicalClaim`: `false`.
- Disclaimer: "Synthetic training content for educational practice only. Every client, situation, and detail in this
  catalog is fictional and invented. This is not clinical care, diagnosis, treatment, or a claim of therapeutic
  efficacy, and it must not be used as patient data."
- Recorded approval scope: "Synthetic training practice for the pilot-truth trainee journey; three authored scenarios
  only; no clinical or efficacy claims."
- Loader: `apps/web/src/lib/training/catalog.ts` (`loadScenarioCatalog`, `selectScenario`, `getScenarioById`) fails
  closed. A malformed catalog, a missing approval record, a `contentClass` other than `synthetic-training-only`, or a
  `clinicalClaim` other than the boolean `false` refuses the whole catalog as `not-approved` with an empty scenario
  list. The legacy `apps/web/src/data/scenarios.ts` list is a separate simulator fixture and is not read here.
- Approval boundary: the recorded approval covers only these three authored synthetic training scenarios for the
  pilot-truth journey. Faculty/clinical selection and approval of the pilot scenario set and supervisor rubric,
  calibration and disagreement handling, and transcript evidence rules remain open per L06; the planning register
  remains NO-GO. No clinical, therapeutic, or efficacy claim is made.

## Authored scenarios

### 1. `synthetic-meeting-discomfort` — Discomfort in a team meeting

- Difficulty: beginner; tags: workplace, communication, confidence.
- Fictional client: Jordan, 29, woman; reserved and thoughtful, slow to warm up; feels uncomfortable speaking up in team
  meetings and worries about being judged; triggers: group meetings, being interrupted; strengths: observant, articulate
  one-to-one.
- Opening client turn: "I have been dreading our team meetings lately. I have things I want to say, but when the room
  gets quiet and everyone looks at me, I just freeze."
- Client replies: generated at session time by the configured training model from the persisted transcript, scenario
  profile, and opening turn. The catalog carries no reply script, keyword rules, or fallback text; the model output is
  validated and failures return typed `503`/`502` responses instead of scripted replies.
- Rubric dimensions (`maxScore: 4` each):

| Dimension | Label | Weight | Indicators |
| --- | --- | ---: | --- |
| `open_questions` | Open questions | 0.35 | what, how, tell me, describe |
| `reflection` | Reflection | 0.35 | sounds like, it seems, you feel, you notice |
| `collaboration` | Collaboration | 0.30 | what would help, what might, next step, together |

### 2. `synthetic-missed-goal` — When a goal was missed

- Difficulty: intermediate; tags: goals, self-criticism, accountability.
- Fictional client: Sam, 41, man; direct and self-critical, goal-oriented; feels frustrated and stuck after missing a
  personal deadline and worries about letting others down; triggers: deadlines, disappointment; strengths: determined,
  honest.
- Opening client turn: "I said I would finish the project by Friday, and I did not. I keep going over what I got wrong.
  I do not want to make excuses, but I feel stuck."
- Client replies: generated at session time by the configured training model from the persisted transcript, scenario
  profile, and opening turn. The catalog carries no reply script, keyword rules, or fallback text; the model output is
  validated and failures return typed `503`/`502` responses instead of scripted replies.
- Rubric dimensions (`maxScore: 4` each):

| Dimension | Label | Weight | Indicators |
| --- | --- | ---: | --- |
| `exploring_experience` | Exploring the experience | 0.35 | what happened, tell me, how did, describe |
| `non_judgmental_reflection` | Non-judgmental reflection | 0.35 | sounds like, it seems, you feel, makes sense |
| `collaborative_planning` | Collaborative planning | 0.30 | what would help, next step, smaller, together |

### 3. `synthetic-asking-help` — Asking for help

- Difficulty: advanced; tags: support, self-reliance, boundaries.
- Fictional client: Riley, 26, non-binary; independent and conscientious, reluctant to lean on others; wants to ask for
  help but fears being too much for other people; triggers: needing support, conflict; strengths: reliable, empathetic.
- Opening client turn: "I have been telling everyone I am fine, but I am not really. I do not know how to ask for help
  without feeling like I am too much."
- Client replies: generated at session time by the configured training model from the persisted transcript, scenario
  profile, and opening turn. The catalog carries no reply script, keyword rules, or fallback text; the model output is
  validated and failures return typed `503`/`502` responses instead of scripted replies.
- Rubric dimensions (`maxScore: 4` each):

| Dimension | Label | Weight | Indicators |
| --- | --- | ---: | --- |
| `validation` | Validation | 0.30 | makes sense, sounds like, you feel, understandable |
| `exploring_fears` | Exploring fears | 0.35 | what worries, what would happen, tell me, how does |
| `empowering_choice` | Empowering choice | 0.35 | what would help, what might, you could, small step |

## Model-backed rubric helper

`apps/web/src/lib/training/rubric.ts` validates and scores model-generated rubric feedback for synthetic practice. The
configured training model supplies dimension scores and cited trainee turn IDs; the helper never invents dimension
scores and never calls the network itself.

- `buildRubricEvaluation` requires the model output to cover every rubric dimension with a finite score in `0..maxScore`
  and at least one persisted trainee turn citation per dimension. Missing, repeated, or unknown dimensions, out-of-range
  scores, and citations that are not persisted trainee turns throw `RubricInvalidError` with code `RUBRIC_INVALID` (HTTP
  `502`).
- `validateCitedTurnIds` keeps only unique IDs that match persisted trainee turns; client turns and invented IDs are
  rejected by the model-citation check.
- The helper computes `weightedScore = round4((score / maxScore) * weight)` and `overallScore` out of 100 server-side,
  derives the transcript revision hash binding turn IDs, author roles, and content (`transcriptRevisionHash`), and
  derives content-addressed UUIDv8 feedback IDs from the session ID, transcript revision hash, rubric version, and
  dimension scores (`deriveFeedbackId`).
- Stored feedback comments append the synthetic-practice disclaimer ("Synthetic educational practice only; not clinical
  care.") and state the overall weighted score. The feedback service requires at least one trainee turn and one client
  turn; a one-sided transcript returns `409` with code `coaching-transcript-one-sided` (`TRANSCRIPT_ONE_SIDED_CODE`) and
  stores nothing.
- Migration `040` records one `training_generation_provenance` row per generated reply or rubric feedback
  (`kind=client_reply|rubric`, model, attempts); the app role can only select and insert, and rows cascade-delete with
  their session, message or feedback. There is no scripted fallback when the model is unconfigured or unavailable: the
  routes return `503 LLM_NOT_CONFIGURED`, `503 CLIENT_REPLY_UNAVAILABLE` (with `Retry-After: 1`), or
  `502 CLIENT_REPLY_INVALID` / `RUBRIC_INVALID`.
