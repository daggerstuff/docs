"""Refuse a crisis-fixture regen whose generator has not landed on ai staging.

The ai `test` job compares the shipped crisis JSONL byte for byte with what the
generator emits, so a regen produced from an unmerged ai branch turns
`daggerstuff/ai` staging red the moment it merges here. This check reads each
manifest's generator pin and verifies that file exists, unchanged, in the ai
checkout of `staging`.

A mismatch only blocks the merge when the pull request changes the manifest;
otherwise it is reported as drift so unrelated documentation work is not held
hostage to a fixture that lags ai. A manifest that names no generator has
nothing to trace back to staging, and a comparison that cannot run at all is
an error rather than a clean bill.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

MANIFEST_DIR = "training/execution-2026-10-17"
MANIFEST_GLOB = "scenario-crisis-suite-v*-manifest.json"
FIXTURE_PREFIX = "scenario-crisis-"


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def pins(manifest: dict) -> list[tuple[str | None, str | None]]:
    found: list[tuple[str | None, str | None]] = []
    generator = manifest.get("generator")
    if generator:
        found.append((generator, manifest.get("generator_sha256") or ""))
    else:
        found.append((None, None))
    inherited = manifest.get("inherited_register_rules") or {}
    module = inherited.get("module")
    if module:
        found.append((module, inherited.get("module_sha256") or ""))
    return found


def ai_relative(pin_path: str) -> Path:
    parts = Path(pin_path).parts
    if parts and parts[0] == "ai":
        parts = parts[1:]
    return Path(*parts)


def crisis_fixtures(names: list[str]) -> set[str]:
    return {name.strip() for name in names if Path(name.strip()).name.startswith(FIXTURE_PREFIX)}


def changed_fixtures(docs_root: Path, base: str) -> set[str]:
    try:
        completed = subprocess.run(
            ["git", "-C", str(docs_root), "diff", "--name-only", base, "HEAD", "--", MANIFEST_DIR],
            check=True,
            capture_output=True,
            text=True,
        )
    except (OSError, subprocess.CalledProcessError) as exc:
        stderr = exc.stderr.strip() if isinstance(exc, subprocess.CalledProcessError) else ""
        raise RuntimeError(f"git diff against {base} failed: {stderr or exc}") from exc
    return crisis_fixtures(completed.stdout.splitlines())


def verify(docs_root: Path, ai_root: Path, base: str | None) -> int:
    manifests = sorted((docs_root / MANIFEST_DIR).glob(MANIFEST_GLOB))
    if not manifests:
        print(f"no manifests found under {MANIFEST_DIR}")
        return 1

    touched: set[str] = set()
    if base:
        try:
            touched = changed_fixtures(docs_root, base)
        except RuntimeError as exc:
            print(f"ERROR: {exc}", file=sys.stderr)
            return 2
    blocking = 0
    stale = 0

    for manifest_path in manifests:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        rel = manifest_path.relative_to(docs_root).as_posix()
        for pin, expected in pins(manifest):
            gating = bool(touched) or base is None
            if pin is None:
                message = f"{rel} names no generator, so its fixtures cannot be traced to a landed one"
            else:
                target = ai_root / ai_relative(pin)
                actual = sha256(target) if target.is_file() else None
                if actual == expected:
                    continue
                detail = (
                    "which is missing from the ai checkout"
                    if actual is None
                    else f"at {expected[:16]}, ai staging has {actual[:16]}"
                )
                message = f"{rel} pins {pin} {detail}"
            print(f"{'BLOCKS' if gating else 'stale'}: {message}")
            if gating:
                blocking += 1
            else:
                stale += 1

    if blocking:
        print(
            f"\n{blocking} pin(s) do not match ai staging. Regenerate the fixtures from a generator "
            "that has landed on staging, then open the regen."
        )
        return 1

    if stale:
        print(
            f"\n{stale} pin(s) lag ai staging; this change does not touch the crisis fixtures, so it is reported only"
        )
        return 0

    print("crisis fixture pins match ai staging")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--docs-root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--ai-root", type=Path, required=True)
    parser.add_argument(
        "--base",
        default=None,
        help="git ref to diff against; only crisis fixture changes since it block a merge",
    )
    args = parser.parse_args()
    return verify(args.docs_root, args.ai_root, args.base)


if __name__ == "__main__":
    sys.exit(main())
