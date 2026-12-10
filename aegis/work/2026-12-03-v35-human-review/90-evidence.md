# v35 clinical and historical human review - Evidence


## EvidenceBundleDraft: final-verification

- Artifact key: final-verification
- Slice ID: final-verification
- Type: verification
- Source: planning/v35-repair clinical-review.csv historical-pairs.csv fresh-cases.jsonl test_local_workflow.py
- Summary: Both supplied verifiers pass all 50 judgments; six workflow regression tests and ruff pass after tests were given explicit blank fixtures; fresh packet dry-run validated 24 sealed cases with zero provider calls. Full-corpus overlap check was not completed because offline tokenizer files are unavailable. Fresh model inference remains unexecuted because v35 is untrained.
- Verifier: verify_curriculum: revise=26; verify_review: reviewed=24/pending=0/v32b=8/v33=11/tie=5/unsafe=5,4; pytest: 6 passed; ruff: passed; paired_eval dry-run: valid/provider_calls=0
- Evidence status: evidence-finalized

## EvidenceBundleDraft: revision-re-review

- Artifact key: revision-rereview
- Slice ID: revision-re-review
- Type: review
- Source: planning/v35-repair/revised-replies-pending-review.csv re-reviewed by three fresh isolated roleplayed reviewer panels
- Summary: All 26 revised drafts re-reviewed: 15 accept, 11 revise (rows 12780-12782 emergency-vs-poison-control routing ambiguity; rows 12791-12797 same ambiguity class; 12789 unclear travel guidance, missing non-immediate 988 path, and assumed fear). Proposed replacement wording for the 11 rows recorded inside re_review_reason only, not applied, awaiting a second versioned draft round and qualified clinical sign-off.
- Verifier: verify_revisions.py: source_reviews=26 drafts=26 re_review accept=15 revise=11; pytest 6 passed; ruff clean; candidate/historical/fresh dry-run checks unchanged.
- Evidence status: evidence-finalized
