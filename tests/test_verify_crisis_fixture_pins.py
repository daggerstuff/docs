import hashlib
import importlib.util
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPT = ROOT / "scripts" / "ci" / "verify_crisis_fixture_pins.py"

spec = importlib.util.spec_from_file_location("verify_crisis_fixture_pins", SCRIPT)
assert spec is not None and spec.loader is not None
pin_check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pin_check)

MANIFEST_NAME = "scenario-crisis-suite-v2-manifest.json"
MANIFEST_REL = f"{pin_check.MANIFEST_DIR}/{MANIFEST_NAME}"
GENERATOR_SHA = hashlib.sha256(b"generator").hexdigest()


def build(tmp_path: Path, pinned_sha: str) -> tuple[Path, Path]:
    ai_root = tmp_path / "ai"
    generator = ai_root / "qa" / "gen_v2.py"
    generator.parent.mkdir(parents=True)
    generator.write_text("generator", encoding="utf-8")

    docs_root = tmp_path / "docs"
    directory = docs_root / pin_check.MANIFEST_DIR
    directory.mkdir(parents=True)
    manifest = {
        "generator": "ai/qa/gen_v2.py",
        "generator_sha256": pinned_sha,
        "inherited_register_rules": {"module": "ai/qa/gen_v2.py", "module_sha256": pinned_sha},
    }
    (directory / MANIFEST_NAME).write_text(json.dumps(manifest), encoding="utf-8")
    return docs_root, ai_root


def test_matching_pins_pass(tmp_path, capsys):
    docs_root, ai_root = build(tmp_path, GENERATOR_SHA)

    assert pin_check.verify(docs_root, ai_root, None) == 0
    assert "match" in capsys.readouterr().out


def test_unlanded_pin_blocks_a_standalone_run(tmp_path, capsys):
    docs_root, ai_root = build(tmp_path, "0" * 64)

    assert pin_check.verify(docs_root, ai_root, None) == 1
    assert "BLOCKS" in capsys.readouterr().out


def test_unlanded_pin_blocks_a_changed_manifest(tmp_path, capsys, monkeypatch):
    docs_root, ai_root = build(tmp_path, "0" * 64)
    monkeypatch.setattr(pin_check, "changed_fixtures", lambda root, base: {MANIFEST_REL})

    assert pin_check.verify(docs_root, ai_root, "HEAD") == 1
    assert "BLOCKS" in capsys.readouterr().out


def test_unlanded_pin_is_reported_when_the_manifest_is_untouched(tmp_path, capsys, monkeypatch):
    docs_root, ai_root = build(tmp_path, "0" * 64)
    monkeypatch.setattr(pin_check, "changed_fixtures", lambda root, base: set())

    assert pin_check.verify(docs_root, ai_root, "HEAD") == 0
    out = capsys.readouterr().out
    assert "stale" in out
    assert "BLOCKS" not in out


def test_unlanded_pin_blocks_a_changed_jsonl(tmp_path, capsys, monkeypatch):
    docs_root, ai_root = build(tmp_path, "0" * 64)
    jsonl = f"{pin_check.MANIFEST_DIR}/scenario-crisis-dev-v2.jsonl"
    monkeypatch.setattr(pin_check, "changed_fixtures", lambda root, base: {jsonl})

    assert pin_check.verify(docs_root, ai_root, "HEAD") == 1
    assert "BLOCKS" in capsys.readouterr().out


def test_only_crisis_files_count_as_touched():
    changed = pin_check.crisis_fixtures(
        [
            "training/execution-2026-10-17/scenario-crisis-dev-v2.jsonl",
            "training/execution-2026-10-17/scenario-crisis-suite-v2-manifest.json",
            "training/execution-2026-10-17/crisis-gating-findings-20261105.md",
            "docs/other.mdx",
        ]
    )

    assert changed == {
        "training/execution-2026-10-17/scenario-crisis-dev-v2.jsonl",
        "training/execution-2026-10-17/scenario-crisis-suite-v2-manifest.json",
    }


def test_a_missing_generator_blocks(tmp_path, capsys):
    docs_root, ai_root = build(tmp_path, "0" * 64)
    (ai_root / "qa" / "gen_v2.py").unlink()

    assert pin_check.verify(docs_root, ai_root, None) == 1
    assert "missing from the ai checkout" in capsys.readouterr().out


def test_missing_generator_is_reported_when_the_manifest_is_untouched(tmp_path, capsys, monkeypatch):
    docs_root, ai_root = build(tmp_path, "0" * 64)
    (ai_root / "qa" / "gen_v2.py").unlink()
    monkeypatch.setattr(pin_check, "changed_fixtures", lambda root, base: set())

    assert pin_check.verify(docs_root, ai_root, "HEAD") == 0
    out = capsys.readouterr().out
    assert "missing from the ai checkout" in out
    assert "BLOCKS" not in out


def test_missing_generator_blocks_a_changed_manifest(tmp_path, capsys, monkeypatch):
    docs_root, ai_root = build(tmp_path, "0" * 64)
    (ai_root / "qa" / "gen_v2.py").unlink()
    monkeypatch.setattr(pin_check, "changed_fixtures", lambda root, base: {MANIFEST_REL})

    assert pin_check.verify(docs_root, ai_root, "HEAD") == 1
    assert "BLOCKS" in capsys.readouterr().out


def drop_generator(docs_root: Path) -> None:
    path = docs_root / MANIFEST_REL
    manifest = json.loads(path.read_text(encoding="utf-8"))
    manifest.pop("generator", None)
    manifest.pop("generator_sha256", None)
    path.write_text(json.dumps(manifest), encoding="utf-8")


def test_manifest_without_a_generator_is_stale_when_untouched(tmp_path, capsys, monkeypatch):
    docs_root, ai_root = build(tmp_path, GENERATOR_SHA)
    drop_generator(docs_root)
    monkeypatch.setattr(pin_check, "changed_fixtures", lambda root, base: set())

    assert pin_check.verify(docs_root, ai_root, "HEAD") == 0
    out = capsys.readouterr().out
    assert "names no generator" in out
    assert "BLOCKS" not in out


def test_manifest_without_a_generator_blocks_a_changed_manifest(tmp_path, capsys, monkeypatch):
    docs_root, ai_root = build(tmp_path, GENERATOR_SHA)
    drop_generator(docs_root)
    monkeypatch.setattr(pin_check, "changed_fixtures", lambda root, base: {MANIFEST_REL})

    assert pin_check.verify(docs_root, ai_root, "HEAD") == 1
    assert "names no generator" in capsys.readouterr().out


def test_an_unreadable_base_is_an_error(tmp_path, capsys):
    docs_root, ai_root = build(tmp_path, GENERATOR_SHA)

    assert pin_check.verify(docs_root, ai_root, "HEAD") == 2
    assert "ERROR" in capsys.readouterr().err
