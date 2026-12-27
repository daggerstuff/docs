# Construction release registry and preview artifacts (PIX-4583)

This document describes the versioned construction-release tooling under
`scripts/data/designer/`, the artifacts a release must carry, and the evidence
required before a construction release may be published.

## What is versioned

Every construction release is explainable from its manifest and DVC pointers
without committing raw restricted data to Git:

| Artifact | Schema / builder | Stored as |
| --- | --- | --- |
| Source registry input (policy decisions, reviewer decisions, inspection coverage) | `source_registry.py`, `schemas.SourceAnalysisRecord` | DVC pointer (`source_registry`) + `source_registry_version` |
| Construction records (source ID, analysis ID, unit refs, policy mode, contribution mode, model alias, prompt version, judge results, review outcome, content hashes) | `schemas.ConstructionRecord`, `schemas.lineage_columns` | DVC pointer (`construction_records`) |
| Pre-release preview artifact (samples, statistics, lineage summary) | `preview.py` (`PreviewArtifact`, `build_preview_artifact`) | DVC pointer (`preview_artifact`) |
| Split partitions (`train` / `val` / `test`) | `ai/training/dataset_splitter_stratified.py` | `SplitInfo` entries with per-split DVC pointers |
| P13 release manifest (distribution, leakage, provenance, PII, hash, statistics evidence) | `ai/training/release_manifest.py` (`build_release_manifest`) | DVC pointer (`p13_manifest`) referenced by `ReleaseManifest.p13_manifest_pointer` |
| Release manifest (versions, builder config hash, DVC pointers, split info, approval state) | `release_manifest.py` (`ReleaseManifest`, `build_manifest_from_records`) | Git-tracked JSON (or DVC if large) |
| Release registry (release IDs, semantic versions, approval state, manifest path) | `release_registry.py` (`ReleaseRegistry`) | Git-tracked JSONL |
| Lineage audit report (release -> construction -> source chain) | `lineage_audit.py` (`audit_lineage`) | Git-tracked JSON alongside the release record |

## Reproducible commands

Run from the repository root:

```bash
# Designer unit and end-to-end tests (includes the dry-run release)
uv run pytest scripts/data/designer/tests -q

# Dry-run construction release (writes artifacts to a scratch directory)
uv run python scripts/data/designer/scripts/dry_run_construction_release.py \
  --output-dir /tmp/pix4583-dry-run

# Lint and strict type check for the designer package
uv run ruff check scripts/data/designer
uv run --extra dev mypy --explicit-package-bases --follow-imports silent scripts/data/designer
```

The designer package bootstraps the vendored Data Designer sources
(`ai/DataDesigner/packages/*/src`) when the environment does not have
`data-designer` installed, so the commands above work in a clean checkout.

`scripts.data.designer.dvc_pipeline` (`generate_dvc_yaml`,
`generate_params_yaml`) emits the DVC stage metadata for a release. Its single
stage invokes `dry_run_construction_release.py` with the supported CLI flags,
the tracked dry-run fixture registry by default, and declares every release
artifact as an output.

Tracked fixtures used by tests and the dry run:

- `scripts/data/designer/fixtures/representative_sources.jsonl` — two
  representative sources (one direct-use, one evaluation-only).
- `scripts/data/designer/fixtures/dry_run_sources.jsonl` — seven release-eligible
  direct-use sources that exercise the 70/15/15 stratified split gates.

The production registry path remains
`ai/data/curated/construction/source_registry/representative_sources.jsonl`
(DVC-tracked; ignored by Git via `ai/data/curated/.gitignore`).

## Dry-run artifacts

`dry_run_construction_release.py` writes:

```text
<output-dir>/
  construction_records.jsonl
  preview/PVW-001.json
  split/train.jsonl
  split/val.jsonl
  split/test.jsonl
  p13_release_manifest.json
  manifest.json
  release_registry.jsonl
  lineage_audit.json
```

It exits `0` only when all of these checks pass:

- `manifest_created`, `dvc_pointers_present` (source registry, construction
  records, preview artifact, train/val/test splits, P13 manifest)
- `preview_artifact_created`, `release_registered`
- `lineage_audit_passed`, `no_missing_source_refs`, `no_missing_review_refs`,
  `no_audit_findings`
- `split_gates_passed`, `split_linked`
- `gate_p13_linked`, `p13_evidence_complete`
- `traceability_fields_present`

## Evidence required to publish a release

A release may move from `pending` to `approved` only when all of the following
are present and reviewable:

1. **Registry inputs are versioned.** The source registry declares
   `registry_version`, policy decisions (`license_and_use_policy`,
   `direct_use_approved`), reviewer decisions, and complete inspection coverage.
   The manifest carries `source_registry_version` and a `source_registry` DVC
   pointer.
2. **Construction records are versioned.** `construction_records.jsonl` has a
   `construction_records` DVC pointer, and the manifest records
   `construction_spec_version`, `prompt_version`, `model_alias`, and a computed
   `builder_config_hash` (SHA-256 of the canonical built builder config).
3. **Preview artifact exists.** A `PVW-###` preview with sample rows,
   statistics, and lineage summary is attached through a `preview_artifact`
   DVC pointer.
4. **Split linkage is complete.** `manifest.split_info` has `train`, `val`, and
   `test` entries with record counts and DVC pointers whose totals match
   `construction_summary.record_count`. The split passes
   `training.dataset_splitter_stratified.integrity_gates`: hash-disjoint,
   source-family disjoint, evaluation-in-train blocked, ratio within ±2pp of
   70/15/15, and domain balance within ±2pp (noise-aware for small strata).
5. **P13 gate linkage is complete.** `manifest.gate_p13_passed` is `true` only
   when the P13 manifest reports `gates_passed: true`, carries all six evidence
   categories (`distribution`, `leakage`, `provenance`, `pii`, `hash`,
   `statistics`), and is referenced by `manifest.p13_manifest_pointer`.
6. **Lineage audit passes cleanly.** `lineage_audit.json` has
   `overall_status: "pass"`, `failed: 0`, and no findings. Every construction
   record resolves its `source_id`, `analysis_id`, and `source_unit_refs` in the
   source registry; its policies are a subset of the source policies; its
   contribution mode matches the selected analysis; its review outcome is
   `approved`; and the source passes `assert_release_eligible`.
7. **Traceability fields are populated.** The manifest summary records source
   IDs, analysis IDs, source-unit references, `policy_modes`,
   `contribution_modes`, judge-score summary, and human-review status, alongside
   the top-level approval state.
8. **Approval is recorded.** The release registry entry is `pending` until a
   reviewer calls `ReleaseRegistry.approve(release_id, approved_by=...,
   approved_at=...)` (and the manifest is approved with the same metadata).
   Approval requires `human_review_status=approved`.
9. **Restricted/evaluation boundaries are preserved.** Records using
   `eval_only`, `research_only`, `provenance_audit`, or `manifest_only`
   policies, or `evaluation_structure` / `research_only` contribution modes,
   are rejected from construction releases. `direct_seed` construction requires
   `direct_use_approved` on the source and a matching selected-analysis mode:
   an approved abstraction (`abstracted_pattern` / `rag_knowledge`) is never
   treated as direct-source permission.
10. **Git/DVC hygiene.** Commit manifests, registry JSONL, audit reports, and
    `.dvc` pointers; never commit raw restricted or evaluation data. Publish
    pointers with `dvc add <artifact>` / `dvc push` against the configured
    remote (`ai/.dvc/config`, `r2_pixel`) and record the resulting release
    version.
