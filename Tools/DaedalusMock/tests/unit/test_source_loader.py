from pathlib import Path

from daedalus_mock.source_loader import SourceLoader, load_manifest


def write_source(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(text.encode("cp1251"))


def test_reads_win1251_and_tracks_source_locations(tmp_path: Path) -> None:
    write_source(tmp_path / "Story" / "Greeting.d", 'var string text;\ntext = "Привет";\n')

    document = SourceLoader(tmp_path).load_entries(["story/greeting.d"])[0]

    assert document.relative_path == Path("Story/Greeting.d")
    assert '"Привет"' in document.text
    location = document.location_at(document.text.index("Привет"))
    assert location.path == Path("Story/Greeting.d")
    assert (location.line, location.column) == (2, 9)


def test_src_entries_are_ordered_and_relative_to_the_src_file(tmp_path: Path) -> None:
    write_source(tmp_path / "Lists" / "First.d", "const int FIRST = 1;")
    write_source(tmp_path / "Lists" / "Second.d", "const int SECOND = 2;")
    write_source(tmp_path / "Lists" / "Nested.src", "Second.d\nFirst.d\n")

    documents = SourceLoader(tmp_path).load_entries(["lists/nested.src"])

    assert [document.relative_path.as_posix() for document in documents] == [
        "Lists/Second.d",
        "Lists/First.d",
    ]


def test_wildcards_are_case_insensitive_sorted_and_suppress_duplicates(
    tmp_path: Path,
) -> None:
    write_source(tmp_path / "Story" / "beta.D", "const int BETA = 1;")
    write_source(tmp_path / "Story" / "Alpha.d", "const int ALPHA = 1;")
    write_source(tmp_path / "Story" / "sources.src", "*.d\nAlpha.d\n")

    documents = SourceLoader(tmp_path).load_entries(
        ["STORY/SOURCES.SRC", "story/BETA.d"]
    )

    assert [document.relative_path.as_posix() for document in documents] == [
        "Story/Alpha.d",
        "Story/beta.D",
    ]


def test_manifest_root_is_relative_to_manifest_file(tmp_path: Path) -> None:
    write_source(tmp_path / "Scripts" / "One.d", "const int ONE = 1;")
    write_source(tmp_path / "Scripts" / "Two.d", "const int TWO = 2;")
    config = tmp_path / "config" / "manifest.toml"
    config.parent.mkdir()
    config.write_text(
        "\n".join(
            [
                "[sources]",
                'root = "../Scripts"',
                'encoding = "cp1251"',
                'entries = ["two.d", "ONE.D"]',
            ]
        ),
        encoding="utf-8",
    )

    corpus = load_manifest(config)

    assert corpus.root == (tmp_path / "Scripts").resolve()
    assert [document.relative_path.name for document in corpus.documents] == [
        "Two.d",
        "One.d",
    ]


def test_duplicate_source_is_kept_at_its_first_position(tmp_path: Path) -> None:
    write_source(tmp_path / "A.d", "const int A = 1;")
    write_source(tmp_path / "B.d", "const int B = 1;")
    write_source(tmp_path / "All.src", "A.d\nB.d\nA.d\n")

    documents = SourceLoader(tmp_path).load_entries(["B.d", "All.src"])

    assert [document.relative_path.name for document in documents] == ["B.d", "A.d"]


def test_thereef_manifest_loads_the_expected_mvp_sources() -> None:
    project_dir = Path(__file__).parents[2]

    corpus = load_manifest(project_dir / "config" / "thereef_mvp.toml")

    relative_paths = [document.relative_path.as_posix() for document in corpus.documents]
    assert len(relative_paths) == 24
    assert relative_paths[:5] == [
        "_intern/Constants.d",
        "_intern/Classes.d",
        "AI/AI_Intern/AI_Constants.d",
        "Story/Story_Globals.d",
        "Story/NPC_Globals.d",
    ]
    assert relative_paths[-1] == "Story/Startup.d"
    assert "Story/Missions/MIS_Arrival.d" in relative_paths
    assert "Story/Dialogues/DIA_Baron.d" in relative_paths
    assert "Story/NPC/NPC_Rigger.d" in relative_paths
