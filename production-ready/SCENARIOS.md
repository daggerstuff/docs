# Pilot scenarios and rubric — synthetic training catalog

**Status:** authored synthetic training catalog `2.0.0` with rubric version `2026.12.1`, stored in `apps/web/src/data/scenarios/catalog.v2.json`. The catalog carries a recorded synthetic-training-content approval for the pilot-truth trainee journey (`approvedBy: "pilot-truth synthetic training content owner"`, `approvedAt: "2026-12-29T00:00:00.000Z"`). This is not faculty or clinical approval for a live pilot and is not launch authorization. `planning/pilot-readiness-2026-11-04/LAUNCH_DECISIONS.md` remains **NO-GO** for enrollment and customer launch, and L06 (Scenarios and rubric, Faculty/clinical education) remains **OWNER DECISION**.

## Catalog scope and disclaimer

- Artifact: `apps/web/src/data/scenarios/catalog.v2.json` (`schemaVersion: 2`).
- `contentClass`: `synthetic-training-only`; `clinicalClaim`: `false`.
- Disclaimer: "Synthetic training content for educational practice only. Every client, situation, and detail in this catalog is fictional and invented. This is not clinical care, diagnosis, treatment, or a claim of therapeutic efficacy, and it must not be used as patient data."
- Recorded approval scope: "Synthetic training practice for the pilot-truth trainee journey; three authored scenarios only; no clinical or efficacy claims."
- Loader: `apps/web/src/lib/training/catalog.ts` (`loadScenarioCatalog`, `selectScenario`, `getScenarioById`) fails closed. A malformed catalog, a missing approval record, a `contentClass` other than `synthetic-training-only`, or a `clinicalClaim` other than the boolean `false` refuses the whole catalog as `not-approved` with an empty scenario list. The legacy `apps/web/src/data/scenarios.ts` list is a separate simulator fixture and is not read here.
- Approval boundary: the recorded approval covers only these three authored synthetic training scenarios for the pilot-truth journey. Faculty/clinical selection and approval of the pilot scenario set and supervisor rubric, calibration and disagreement handling, and transcript evidence rules remain open per L06; the planning register remains NO-GO. No clinical, therapeutic, or efficacy claim is made.

## Authored scenarios

### 1. `synthetic-meeting-discomfort` — Discomfort in a team meeting

- Difficulty: beginner; tags: workplace, communication, confidence.
- Fictional client: Jordan, 29, woman; reserved and thoughtful, slow to warm up; feels uncomfortable speaking up in team meetings and worries about being judged; triggers: group meetings, being interrupted; strengths: observant, articulate one-to-one.
- Opening client turn: "I have been dreading our team meetings lately. I have things I want to say, but when the room gets quiet and everyone looks at me, I just freeze."
- Reply script: three scripted turns (`turnIndex` 0–2) with keyword rules and a default reply each, plus fallback "I am still thinking that through. Could you ask me a little more about what you mean?" Rule themes: feelings / meeting / avoidance (turn 0); practice / preparation / being judged (turn 1); support / first step (turn 2).
- Rubric dimensions (`maxScore: 4` each):

| Dimension | Label | Weight | Indicators |
| --- | --- | ---: | --- |
| `open_questions` | Open questions | 0.35 | what, how, tell me, describe |
| `reflection` | Reflection | 0.35 | sounds like, it seems, you feel, you notice |
| `collaboration` | Collaboration | 0.30 | what would help, what might, next step, together |

### 2. `synthetic-missed-goal` — When a goal was missed

- Difficulty: intermediate; tags: goals, self-criticism, accountability.
- Fictional client: Sam, 41, man; direct and self-critical, goal-oriented; feels frustrated and stuck after missing a personal deadline and worries about letting others down; triggers: deadlines, disappointment; strengths: determined, honest.
- Opening client turn: "I said I would finish the project by Friday, and I did not. I keep going over what I got wrong. I do not want to make excuses, but I feel stuck."
- Reply script: three scripted turns (`turnIndex` 0–2) with keyword rules and a default reply each, plus fallback "Could you say more about that? I want to make sure I am answering the right question." Rule themes: self-blame / stuck / what happened (turn 0); kindness / pattern / what matters (turn 1); next step / support / realistic adjustment (turn 2).
- Rubric dimensions (`maxScore: 4` each):

| Dimension | Label | Weight | Indicators |
| --- | --- | ---: | --- |
| `exploring_experience` | Exploring the experience | 0.35 | what happened, tell me, how did, describe |
| `non_judgmental_reflection` | Non-judgmental reflection | 0.35 | sounds like, it seems, you feel, makes sense |
| `collaborative_planning` | Collaborative planning | 0.30 | what would help, next step, smaller, together |

### 3. `synthetic-asking-help` — Asking for help

- Difficulty: advanced; tags: support, self-reliance, boundaries.
- Fictional client: Riley, 26, non-binary; independent and conscientious, reluctant to lean on others; wants to ask for help but fears being too much for other people; triggers: needing support, conflict; strengths: reliable, empathetic.
- Opening client turn: "I have been telling everyone I am fine, but I am not really. I do not know how to ask for help without feeling like I am too much."
- Reply script: three scripted turns (`turnIndex` 0–2) with keyword rules and a default reply each, plus fallback "I am not sure how to answer that yet. Could you ask me another way?" Rule themes: burden / saying I am fine / help (turn 0); trust / fear / small start (turn 1); boundaries / specific request / next step (turn 2).
- Rubric dimensions (`maxScore: 4` each):

| Dimension | Label | Weight | Indicators |
| --- | --- | ---: | --- |
| `validation` | Validation | 0.30 | makes sense, sounds like, you feel, understandable |
| `exploring_fears` | Exploring fears | 0.35 | what worries, what would happen, tell me, how does |
| `empowering_choice` | Empowering choice | 0.35 | what would help, what might, you could, small step |

## Deterministic rubric engine

`apps/web/src/lib/training/rubric.ts` implements the deterministic rubric used for synthetic practice feedback. It uses no network, storage, clock or randomness: the same transcript and rubric always produce the same dimension scores, transcript revision hash, citations and content-addressed feedback ID.

- `evaluateRubric` requires at least one trainee turn and one client turn. A one-sided transcript throws `OneSidedTranscriptError` with code `coaching-transcript-one-sided` (exported as `TRANSCRIPT_ONE_SIDED_CODE`).
- Each dimension score is `min(maxScore, matched indicators)` across trainee turns; `weightedScore = round4((score / maxScore) * weight)`; `overallScore` is the weighted sum expressed out of 100.
- Citations are validated against persisted trainee turn IDs only (`validateCitedTurnIds`); client turns and invented IDs are dropped, and a dimension with no matching trainee turn cites the latest trainee turn.
- Feedback IDs are UUIDv8 values derived from the SHA-256 of the session ID, transcript revision hash, rubric version and dimension scores (`deriveFeedbackId`). The transcript revision hash binds turn IDs, author roles and content (`transcriptRevisionHash`).
- The generated comment states the rubric version, each dimension score, the overall weighted score, the cited trainee turn count, and that the feedback is synthetic educational practice only, not clinical care.
