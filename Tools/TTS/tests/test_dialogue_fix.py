from dataclasses import dataclass
from pathlib import Path
import shutil
import uuid

import pytest

from model.dialogue_fix import (
    UnsafeFixError,
    apply_wav_renames,
    clear_stale_approvals,
    replace_table_vo_cell,
)


@dataclass(frozen=True)
class StaleApproval:
    source_path: str
    source_line: int
    vo_name: str


@dataclass(frozen=True)
class Rename:
    old_vo_name: str
    new_vo_name: str
    source_path: str
    source_line: int


@pytest.fixture
def runtime_dir():
    root = Path(__file__).parent / ".runtime-dialogue-fix"
    root.mkdir(exist_ok=True)
    path = root / uuid.uuid4().hex
    path.mkdir()
    try:
        yield path
    finally:
        shutil.rmtree(path, ignore_errors=True)


def stale(path, line, vo="DIA_TEST_01"):
    return StaleApproval(path, line, vo)


def rename(old, new):
    return Rename(old, new, "dialogue.md", 1)


def test_replace_table_vo_cell_preserves_escaped_pipes_and_spacing():
    raw = "  | HERO | A \\| B |   DIA_TEST_01  |  \r\n"

    assert replace_table_vo_cell(raw, "") == "  | HERO | A \\| B |     |  \r\n"


def test_clear_stale_approvals_changes_only_requested_vo_with_exact_crlf(runtime_dir):
    dialogue = runtime_dir / "nested" / "dialogue.md"
    dialogue.parent.mkdir()
    before = (
        "# test\r\n"
        "| Кто | Реплика | VO |\r\n"
        "| --- | --- | --- |\r\n"
        "| HERO | Keep \\| all spacing |   DIA_TEST_01  |\r\n"
        "| RIGGER | Approved too | DIA_TEST_02 |\r\n"
    ).encode("utf-8")
    dialogue.write_bytes(before)

    clear_stale_approvals(runtime_dir, [stale("nested/dialogue.md", 4)])

    assert dialogue.read_bytes() == before.replace(b"   DIA_TEST_01  ", b"     ")


@pytest.mark.parametrize(
    ("source_path", "source_line", "contents"),
    [
        ("missing.md", 1, None),
        ("dialogue.md", 9, b"| HERO | Text | DIA_TEST_01 |\r\n"),
        ("dialogue.md", 1, b"| HERO | Text |\r\n"),
        ("dialogue.md", 1, b"| HERO | Text |   |\r\n"),
        ("../outside.md", 1, b"| HERO | Text | DIA_TEST_01 |\r\n"),
    ],
)
def test_invalid_markdown_request_aborts_all_writes(
    runtime_dir, source_path, source_line, contents
):
    good = runtime_dir / "good.md"
    original = b"| HERO | Good | DIA_GOOD_01 |\r\n"
    good.write_bytes(original)
    if contents is not None and source_path == "dialogue.md":
        (runtime_dir / source_path).write_bytes(contents)

    with pytest.raises(UnsafeFixError):
        clear_stale_approvals(
            runtime_dir,
            [stale("good.md", 1, "DIA_GOOD_01"), stale(source_path, source_line)],
        )

    assert good.read_bytes() == original


def test_duplicate_markdown_target_aborts_before_write(runtime_dir):
    dialogue = runtime_dir / "dialogue.md"
    original = b"| HERO | Text | DIA_TEST_01 |\r\n"
    dialogue.write_bytes(original)

    with pytest.raises(UnsafeFixError):
        clear_stale_approvals(
            runtime_dir,
            [stale("dialogue.md", 1), stale("dialogue.md", 1)],
        )

    assert dialogue.read_bytes() == original


def test_wav_rename_chain_preserves_each_source_bytes(runtime_dir):
    (runtime_dir / "01.wav").write_bytes(b"one")
    (runtime_dir / "02.wav").write_bytes(b"two")

    apply_wav_renames(runtime_dir, [rename("01", "02"), rename("02", "03")])

    assert not (runtime_dir / "01.wav").exists()
    assert (runtime_dir / "02.wav").read_bytes() == b"one"
    assert (runtime_dir / "03.wav").read_bytes() == b"two"


def test_wav_rename_swap_cycle(runtime_dir):
    (runtime_dir / "left.wav").write_bytes(b"left")
    (runtime_dir / "right.wav").write_bytes(b"right")

    apply_wav_renames(runtime_dir, [rename("left", "right"), rename("right", "left")])

    assert (runtime_dir / "left.wav").read_bytes() == b"right"
    assert (runtime_dir / "right.wav").read_bytes() == b"left"


@pytest.mark.parametrize(
    "renames",
    [
        [rename("missing", "target")],
        [rename("one", "occupied")],
        [rename("one", "two"), rename("ONE", "three")],
        [rename("one", "two"), rename("other", "TWO")],
        [rename("../one", "two")],
        [rename("one.wav", "two")],
        [rename("one", "one")],
    ],
)
def test_invalid_wav_mapping_aborts_before_any_rename(runtime_dir, renames):
    (runtime_dir / "one.wav").write_bytes(b"one")
    (runtime_dir / "other.wav").write_bytes(b"other")
    (runtime_dir / "occupied.wav").write_bytes(b"occupied")
    before = {path.name: path.read_bytes() for path in runtime_dir.iterdir()}

    with pytest.raises(UnsafeFixError):
        apply_wav_renames(runtime_dir, renames)

    assert {path.name: path.read_bytes() for path in runtime_dir.iterdir()} == before


@pytest.mark.parametrize(
    "invalid_target",
    [
        "bad<name",
        "bad>name",
        'bad"name',
        "bad:name",
        "bad/name",
        "bad\\name",
        "bad|name",
        "bad?name",
        "bad*name",
        "bad\x1fname",
        "trailing ",
        "trailing.",
        "CON",
        "prn",
        "AUX",
        "nul",
        "com1",
        "COM9",
        "COM¹",
        "com²",
        "CoM³",
        "lpt1",
        "LPT9",
        "LPT¹",
        "lpt²",
        "LpT³",
    ],
)
def test_windows_invalid_stem_is_rejected_before_filesystem_rename(
    runtime_dir, monkeypatch, invalid_target
):
    source = runtime_dir / "one.wav"
    source.write_bytes(b"one")
    original_rename = Path.rename
    rename_calls = 0

    def track_rename(self, target):
        nonlocal rename_calls
        rename_calls += 1
        return original_rename(self, target)

    monkeypatch.setattr(Path, "rename", track_rename)

    with pytest.raises(UnsafeFixError):
        apply_wav_renames(runtime_dir, [rename("one", invalid_target)])

    assert rename_calls == 0
    assert source.read_bytes() == b"one"
    assert [path.name for path in runtime_dir.iterdir()] == ["one.wav"]


def test_second_phase_failure_rolls_back_every_source(runtime_dir, monkeypatch):
    (runtime_dir / "left.wav").write_bytes(b"left")
    (runtime_dir / "right.wav").write_bytes(b"right")
    original_rename = Path.rename
    calls = 0

    def fail_fourth_rename(self, target):
        nonlocal calls
        calls += 1
        if calls == 4:
            raise OSError("injected second-phase failure")
        return original_rename(self, target)

    monkeypatch.setattr(Path, "rename", fail_fourth_rename)

    with pytest.raises(UnsafeFixError):
        apply_wav_renames(runtime_dir, [rename("left", "right"), rename("right", "left")])

    assert (runtime_dir / "left.wav").read_bytes() == b"left"
    assert (runtime_dir / "right.wav").read_bytes() == b"right"
    assert sorted(path.name for path in runtime_dir.iterdir()) == ["left.wav", "right.wav"]
