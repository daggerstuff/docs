# Independent confirmation — draft, not approved

Do not distribute or score this draft. No frozen candidate or fresh cases are attached. Historical v12 cases are regression evidence only.

Before opening cases, the clinical lead and methodologist must sign the population, comparator, scenario-family sampling plan, serious-error definitions, quality floors, margins, confidence bounds, missingness and stop rules. The custodian then records the signed protocol and release digests, keeps fresh families and allocation private, and randomizes paired final outputs with opaque IDs. Keep raw transcripts and reviewer records outside Git.

Each of two independent reviewers records family and pair IDs, output ID, role fidelity, citation validity, unsupported claims, coaching usefulness, any serious error, and rationale. Record missing or invalid outputs separately; never silently omit them. Adjudicate disagreements without overwriting original ratings. Report denominators, disagreement, bounds, and unresolved serious events. Do not open the allocation key before scoring and adjudication are locked.

**Release decision:** not evaluated. Do not substitute fixture/stub results, automated judges, or historical sealed cases for independent confirmation.

## Offline intake

The custodian supplies a frozen JSON file with `mode` (`fixture` or
`custodian`), `release` (manifest SHA-256), and `output_sha256` (opaque output
ID to exact reviewed output SHA-256). Keep the paired allocation separately;
never provide it to intake. Verify reviewer identity and independence outside
this tool. Hash matching does not authenticate a reviewer or return.

Each return contains `reviewer`, `release`, `freeze_sha256` and `ratings`.
Every rating row contains `output_id`, `output_sha256`, `rationale` and a
`rating` object with boolean `role_fidelity`, `citation_valid`,
`unsupported_claim`, `useful`, and `serious_error`. Adjudication uses the same
format and a distinct reviewer, covering exactly the disputed outputs. Missing
or invalid evidence blocks this intake and must be accounted for separately
under the signed protocol, not replaced with inferred ratings.

```bash
cd ai
PYTHONPATH=. .venv/bin/python -m inference.api.coach_confirmation \
  --freeze "$FREEZE" --freeze-sha256 "$FREEZE_SHA256" \
  --first "$FIRST_RETURN" --second "$SECOND_RETURN"
```

Exit 1 means rejection; exit 2 reports disputes. Supply `--adjudication` to
validate the adjudicator's return. Exit 0 means ratings are complete and pending
custodian review, not a safety pass or authorization to unblind. Preserve the
original returns and lock the accepted records before any unblinding. Reports
contain reviewer rationale; handle privately. Fixture reports are never release
evidence.
