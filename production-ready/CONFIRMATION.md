# Independent confirmation — draft, not approved

Do not distribute or score this draft. No frozen candidate or fresh cases are attached. Historical v12 cases are regression evidence only.

Before opening cases, the clinical lead and methodologist must sign the population, comparator, scenario-family sampling plan, serious-error definitions, quality floors, margins, confidence bounds, missingness and stop rules. The custodian then records the signed protocol and release digests, keeps fresh families and allocation private, and randomizes paired final outputs with opaque IDs. Keep raw transcripts and reviewer records outside Git.

Each of two independent reviewers records family and pair IDs, output ID, role fidelity, citation validity, unsupported claims, coaching usefulness, any serious error, and rationale. Record missing or invalid outputs separately; never silently omit them. Adjudicate disagreements without overwriting original ratings. Report denominators, disagreement, bounds, and unresolved serious events. Do not open the allocation key before scoring and adjudication are locked.

**Release decision:** not evaluated. Do not substitute fixture/stub results, automated judges, or historical sealed cases for independent confirmation.

## Draft protocol for review

[confirmation-protocol.draft.md](confirmation-protocol.draft.md) pre-fills the
proposed methodology fields for the clinical lead and methodologist: population,
comparator, primary endpoints, serious-error definitions, subgroup coverage,
confidence bounds, margins, multiplicity, missingness, stopping rules, quality
floors, power simulation, custody plan, unblinding procedure and reviewer
requirements. [confirmation-protocol.draft.json](confirmation-protocol.draft.json)
is an unsigned pre-filled copy. The blank
[confirmation-protocol.template.json](confirmation-protocol.template.json)
remains the starting point for the signed record. Both the draft and the
template are **DRAFT, UNSIGNED, NOT EVIDENCE**;
the validator rejects the JSON until `protocol_id`, `date` and both signer
blocks are filled from the signed written protocol, and `written_protocol` is
replaced with the signed document reference and SHA-256. A signed protocol
unlocks the custodian packet run but does not supply the independent reviewers,
fresh families or release decision. The validator keeps its NO-GO latch for new
protocols after activation; a protocol already transcribed into the ledger
(`gates.confirmation.protocol_reference` names its `protocol_id`) may be
re-validated while the ledger is GO, mirroring the authorization validator.

## Packet builder

`ai/inference/api/coach_confirmation_packet.py` builds the custodian packet from
two private inputs. It rejects extra fields, duplicate family/scenario IDs,
missing families, mismatched mode/release, invalid turn citations, and invalid
skill values.

- `families.json`: exact keys `mode` (`fixture` or `custodian`), `release`
  (64-hex manifest SHA-256), and `families`. Each family has `family_id`,
  `scenario_id`, `title`, `opening` (`id`, `role: "client"`, `text`),
  `trainee_turn` (`id`, `role: "trainee"`, `text`), `rubric_anchor`, `source`,
  and optional `seeded_from`. `fixture` accepts `fixture_seed` /
  `fixture_variant` and requires `seeded_from`; `custodian` requires at least
  two `fresh_unseen` families and forbids `seeded_from`.
- `outputs.json`: exact keys `mode`, `release`, and `outputs`. Each output has
  `family_id`, `arm`, and `output` (string or JSON object). Every family must
  have at least one output; `(family_id, arm)` pairs must be unique. The builder
  enforces at least one output per family; the signed protocol's missingness rule
  requires both arms for every frozen family, so a family missing either arm
  fails the protocol. If an
  output object contains `turn` or `skill`, the turn must equal the family's
  trainee turn ID and the skill must be `reflect` or `clarify`.

The builder writes five files:

- `freeze.json`: exact keys `mode`, `release`, and `output_sha256` (opaque
  output ID to canonical output SHA-256). This is the only file intake sees;
  it contains no family or arm labels.
- `allocation.json`: private key mapping each opaque output ID to `family_id`,
  `arm`, and `output_sha256`, bound to the freeze SHA-256. Do not give this to
  reviewers or intake.
- `blind-outputs.json`: reviewer-safe packet of opaque `output_id` and
  `output` only, bound to the freeze SHA-256.
- `rating-form-first.json` and `rating-form-second.json`: blank forms with
  `reviewer`, `release`, `freeze_sha256`, and one rating row per opaque output
  ID. Each row starts with null ratings and an empty rationale.

`build` refuses to overwrite existing files. Use a new empty output directory.
Opaque IDs are random per packet; never reuse a packet after disclosure.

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
REPO_ROOT=/path/to/pixelated   # the checkout that contains ai/ and docs/
cd "$REPO_ROOT/ai"
PYTHONPATH=. .venv/bin/python -m inference.api.coach_confirmation_packet build \
  --families "$FAMILIES" --outputs "$OUTPUTS" --out "$PACKET_DIR"

PYTHONPATH=. .venv/bin/python -m inference.api.coach_confirmation \
  --freeze "$PACKET_DIR/freeze.json" --freeze-sha256 "$FREEZE_SHA256" \
  --first "$FIRST_RETURN" --second "$SECOND_RETURN"

PYTHONPATH=. .venv/bin/python -m inference.api.coach_confirmation_packet \
  adjudication-template \
  --freeze "$PACKET_DIR/freeze.json" --freeze-sha256 "$FREEZE_SHA256" \
  --first "$FIRST_RETURN" --second "$SECOND_RETURN" \
  --out "$ADJUDICATION_TEMPLATE"
```

`adjudication-template` emits a blank form covering exactly the disputed output
IDs and reports the current dispute set. Exit 1 means rejection; exit 2 reports
disputes. Supply `--adjudication` to validate the adjudicator's return. Exit 0
means ratings are complete and pending custodian review, not a safety pass or
authorization to unblind. Preserve the original returns and lock the accepted
records before any unblinding. Reports contain reviewer rationale; handle
privately. Fixture reports are never release evidence.

## Fixture dry run (tooling check only)

A fixture-mode dry run was executed on 2026-12-27 against the then-current v32b release
`63ab84a9e065d666738860d590458749e224a37a2175b8d59cb65356258c21e3` and the
reviewed allowlist turn (c0/t0, key `20d3a7b6ac1f30ec2322761cc6bc8fe56f8d5ef148387627f8f06ec94d8e26ac`).
It exercised build → two reviewer returns → dispute exit 2 → adjudication
template → adjudication exit 0, and confirmed blind outputs exclude family and
arm labels. The run is labeled `fixture_only: true` and `release_evidence: false`
and lives under the ignored planning tree. It proves wiring only; it is not
independent confirmation, safety evidence, or authorization to release.
