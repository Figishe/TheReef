from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
from dataclasses import dataclass, field
from datetime import datetime, timezone
from pathlib import Path


from Tools.Setup.gothic_installation import gothic_root, worktree_path


REPOSITORY_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_TITLE = "The Reef Dev"
DEFAULT_DESCRIPTION = "Private dev build"
DEFAULT_TAGS = "Standalone"
PLAY_VIDEO_PATTERN = re.compile(
    r'\bPlayVideo\s*\(\s*"([^"\r\n]+\.bik)"',
    re.IGNORECASE,
)
VANILLA_VIDEOS = frozenset({"credits.bik"})
COMMON_MOD = "TheReef_Common.mod"
SPEECH_MOD = "TheReef_Speech_ru.mod"
SCRIPT_FILES = (
    r"_work\Data\Scripts\_compiled\REEF.DAT",
    r"_work\DATA\Scripts\Content\Cutscene\OU.BIN",
    r"_work\DATA\Scripts\Content\Cutscene\OU.CSL",
)
OPTIONAL_SCRIPT_FILE = r"_work\Data\Scripts\_compiled\OUINFO.INF"
SPEECH_FILES = (r"_work\Data\Sound\SPEECH_THEREEF\*.WAV -r",)
COMPILED_SFX_FILE = r"_work\Data\Scripts\_compiled\SFX.DAT"
COMMON_SOUND_DIR = r"_work\Data\Sound\SOUNDS_THEREEF"
COMMON_REQUIRED_VISUAL_FILES = (
    r"_work\Data\Scripts\_compiled\PARTICLEFX.DAT",
    r"_work\Data\Textures\_compiled\WAVE_FOAM_IMPACT-C.TEX",
    r"_work\Data\Anims\_compiled\RF_HERMIT_WINDCATCHER.MMB",
)


@dataclass(frozen=True)
class LanguageVariant:
    language: str
    ini_name: str
    title: str
    script_archive: str


DEFAULT_LANGUAGE_VARIANTS = (
    LanguageVariant("russian", "TheReef_ru.ini", "The Reef (Russian)", "TheReef_scripts_ru.mod"),
    LanguageVariant("polish", "TheReef_pl.ini", "The Reef (Polish)", "TheReef_scripts_pl.mod"),
)


@dataclass(frozen=True)
class BuildConfig:
    repository_root: Path
    gothic_root: Path
    staging_root: Path | None = None
    source_ini: Path | None = None
    language_variants: tuple[LanguageVariant, ...] = DEFAULT_LANGUAGE_VARIANTS
    language_gothic_roots: dict[str, Path] = field(default_factory=dict)
    loose_videos: bool = False
    version: str | None = None

    def gothic_root_for(self, variant: LanguageVariant) -> Path:
        return self.language_gothic_roots.get(variant.language, self.gothic_root).resolve()


@dataclass(frozen=True)
class BuildMetadata:
    commit: str
    timestamp: str

    @classmethod
    def capture(cls, repository_root: Path) -> BuildMetadata:
        commit = subprocess.check_output(
            ["git", "rev-parse", "--verify", "refs/heads/main^{commit}"],
            cwd=repository_root,
            text=True,
        ).strip()
        timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        return cls(commit, timestamp)


@dataclass(frozen=True)
class BuildResult:
    staging_root: Path
    content_root: Path
    language_map: Path
    ini_files: list[Path]
    vm_files: list[Path]


@dataclass(frozen=True)
class UploadConfig:
    uploader: Path
    content_root: Path
    preview: Path
    languages: Path
    game: str = "g1"
    title: str = DEFAULT_TITLE
    description: str = DEFAULT_DESCRIPTION
    tags: str = DEFAULT_TAGS
    workshop_id: str | None = None
    change_note: str | None = None


@dataclass(frozen=True)
class LauncherBindingConfig:
    mods_yml: Path
    workshop_id: str
    language: str = "russian"


def prepare_workshop_package(config: BuildConfig, metadata: BuildMetadata | None = None) -> BuildResult:
    repository_root = config.repository_root.resolve()
    version = config.version
    if version is None:
        version_file = repository_root / "VERSION"
        if not version_file.is_file():
            version_file = REPOSITORY_ROOT / "VERSION"
        version = version_file.read_text(encoding="utf-8-sig").strip()
    if not re.fullmatch(r"[0-9][0-9A-Za-z.-]*", version):
        raise ValueError(f"Invalid archive version: {version!r}")
    staging_root = (config.staging_root or repository_root / "Tools" / "Build" / "out" / "workshop").resolve()
    content_root = staging_root / "Content"
    modvdf_dir = content_root / "Data" / "ModVDF"
    system_dir = content_root / "System"
    vm_dir = staging_root / "vm"

    modvdf_dir.mkdir(parents=True, exist_ok=True)
    system_dir.mkdir(parents=True, exist_ok=True)
    vm_dir.mkdir(parents=True, exist_ok=True)

    source_system = repository_root / "Gothic" / "system"
    source_ini = config.source_ini or source_system / "TheReef.ini"
    ini_files: list[Path] = []
    archives = [
        (COMMON_MOD, config.gothic_root, "common"),
        (SPEECH_MOD, config.gothic_root, "speech"),
    ]
    for variant in config.language_variants:
        mod_name = variant.script_archive
        archives.append((mod_name, config.gothic_root_for(variant), "scripts"))
        generated_ini = system_dir / variant.ini_name
        description = stage_language_description(repository_root, system_dir, variant)
        generated_ini.write_text(
            render_language_ini(
                source_ini, "  ".join((COMMON_MOD, mod_name, SPEECH_MOD)), variant.title, metadata,
                description=description,
            ),
            encoding="cp1251",
            newline="\r\n",
        )
        ini_files.append(generated_ini)

    language_map = staging_root / "languages.yaml"
    language_map.write_text(
        "".join(f"{variant.language}: {variant.ini_name}\n" for variant in config.language_variants),
        encoding="utf-8",
        newline="\n",
    )

    vm_files = []
    videos = () if config.loose_videos else find_mod_videos(repository_root)
    for mod_name, archive_root, layer in dict.fromkeys(archives):
        vm_path = vm_dir / f"{Path(mod_name).stem}.vm"
        vm_path.write_text(
            render_vm(archive_root.resolve(), modvdf_dir / mod_name, videos, layer, version=version),
            encoding="utf-8",
            newline="\r\n",
        )
        vm_files.append(vm_path)

    return BuildResult(
        staging_root=staging_root,
        content_root=content_root,
        language_map=language_map,
        ini_files=ini_files,
        vm_files=vm_files,
    )


def stage_language_description(
    repository_root: Path, system_dir: Path, variant: LanguageVariant, *, filename: str | None = None,
) -> str | None:
    source = repository_root / "Gothic" / "system" / Path(variant.ini_name).with_suffix(".rtf")
    target = system_dir / (filename or source.name)
    if not source.is_file():
        target.unlink(missing_ok=True)
        return None
    shutil.copyfile(source, target)
    return f"!<symlink>{target.name}"


def render_language_ini(
    source_ini: Path, mod_name: str, title: str, metadata: BuildMetadata | None = None,
    *, description: str | None = None,
) -> str:
    text = read_text_with_fallback(source_ini)
    lines = text.splitlines()
    rendered: list[str] = []
    in_info = False
    in_files = False
    in_debug = False
    info_fields = {"title": f"Title={title}"}
    if description is not None:
        info_fields["description"] = f"Description={description}"
    seen_info_fields: set[str] = set()
    saw_vdf = False
    saw_debug = False
    build_fields = []
    if metadata is not None:
        build_fields = [f"BuildCommit={metadata.commit}", f"BuildTimestamp={metadata.timestamp}"]

    for line in lines:
        stripped = line.strip()
        section = stripped.lower()
        if section.startswith("[") and section.endswith("]"):
            if in_info:
                rendered.extend(value for key, value in info_fields.items() if key not in seen_info_fields)
            if in_files and not saw_vdf:
                rendered.append(f"vdf={mod_name}")
            in_info = section == "[info]"
            in_files = section == "[files]"
            in_debug = section == "[thereef_debug]"
            if in_info:
                seen_info_fields.clear()
            saw_vdf = False if in_files else saw_vdf
            rendered.append(line)
            if in_debug and not saw_debug:
                rendered.extend(build_fields)
                saw_debug = True
            continue

        key, separator, _ = stripped.lower().partition("=")
        if in_info and separator and key in info_fields:
            rendered.append(info_fields[key])
            seen_info_fields.add(key)
            continue
        if in_files and stripped.lower().startswith("vdf="):
            rendered.append(f"vdf={mod_name}")
            saw_vdf = True
            continue
        if in_debug and build_fields and stripped.partition("=")[0].strip().lower() in (
            "buildcommit", "buildtimestamp",
        ):
            continue

        rendered.append(line)

    if in_info:
        rendered.extend(value for key, value in info_fields.items() if key not in seen_info_fields)
    if in_files and not saw_vdf:
        rendered.append(f"vdf={mod_name}")
    if build_fields and not saw_debug:
        rendered.extend(("", "[THEREEF_DEBUG]", *build_fields))

    return "\n".join(rendered).rstrip() + "\n"


def find_referenced_videos(repository_root: Path) -> tuple[str, ...]:
    scripts_root = (
        repository_root
        / "Gothic"
        / "_work"
        / "data"
        / "Scripts"
        / "Content"
    )
    references: dict[str, str] = {}
    if not scripts_root.is_dir():
        return ()

    for script in scripts_root.rglob("*.d"):
        text = script.read_bytes().decode("cp1251")
        uncommented = "\n".join(line.split("//", 1)[0] for line in text.splitlines())
        for match in PLAY_VIDEO_PATTERN.finditer(uncommented):
            reference = match.group(1).replace("/", "\\")
            references.setdefault(reference.casefold(), reference)
    return tuple(sorted(references.values(), key=str.casefold))


def find_mod_videos(repository_root: Path) -> tuple[str, ...]:
    return tuple(
        reference
        for reference in find_referenced_videos(repository_root)
        if reference.casefold() not in VANILLA_VIDEOS
    )


def validate_referenced_videos(config: BuildConfig) -> None:
    references = find_mod_videos(config.repository_root.resolve())
    roots = (
        (
            "repository",
            config.repository_root.resolve() / "Gothic" / "_work" / "data" / "Video",
        ),
        (
            "Gothic build root",
            config.gothic_root.resolve() / "_work" / "data" / "Video",
        ),
    )
    missing = [
        f"{label}: {root / reference}"
        for label, root in roots
        for reference in references
        if not (root / reference).is_file()
    ]
    if missing:
        raise FileNotFoundError(
            "PlayVideo assets must exist in the repository and Gothic build root:\n"
            + "\n".join(missing)
        )


def render_vm(
    gothic_root: Path,
    mod_path: Path,
    videos: tuple[str, ...] = (),
    layer: str = "common",
    *,
    version: str,
) -> str:
    files = [
        r"_work\Data\Presets\LIGHTPRESETS.ZEN",
        r"_work\Data\Worlds\TheReef\MINEVALLEY_FRIENDSSPOT.ZEN",
        r"_work\Data\Worlds\TheReef\REEFINTRO.ZEN",
        r"_work\Data\Worlds\TheReef\REEFCOAST.ZEN",
        r"_work\Data\Worlds\TheReef\REEFOUTRO.ZEN",
        r"_work\Data\Meshes\_compiled\RF_*.MRM",
        r"_work\Data\Meshes\_compiled\OW_*TREE*.MRM",
        r"_work\Data\Meshes\_compiled\DOOR_WOODEN_STATIC.MRM",
        r"_work\Data\Meshes\_compiled\RF_*.MSH",
        r"_work\Data\Textures\_compiled\RF*-C.TEX",
        r"_work\Data\Textures\_compiled\ITRF*-C.TEX",
        r"_work\Data\Textures\_compiled\*SHIP*-C.TEX",
        r"_work\Data\Textures\_compiled\NW_*-C.TEX",
        r"_work\Data\Textures\_compiled\LOADING-C.TEX",
        r"_work\Data\Textures\_compiled\LOADING_REEF*-C.TEX",
        r"_work\Data\Textures\_compiled\STARTSCREEN-C.TEX",
        r"_work\Data\Textures\_compiled\HUM_NOVS_ARMOR_V1-C.TEX",
        r"_work\Data\Textures\_compiled\HUM_BODY_RIGGER_V0_C0-C.TEX",
        r"_work\Data\Textures\_compiled\HUM_RIGGER_PANTS_V0-C.TEX",
        r"_work\Data\Textures\_compiled\OWODWAMOUNTAINCLOSE06-C.TEX",
        r"_work\Data\Textures\_compiled\ITWRITTEN-C.TEX",
        r"_work\Data\Anims\_compiled\COAST_WAVE*.*",
        r"_work\Data\Anims\_compiled\KARAKA_*.*",
        r"_work\Data\Anims\_compiled\*RIGGER*.*",
        *COMMON_REQUIRED_VISUAL_FILES,
        COMPILED_SFX_FILE,
        rf"{COMMON_SOUND_DIR}\*.WAV -r",
    ]
    files.extend(rf"_work\Data\Video\{video}" for video in videos)
    if layer == "scripts":
        files = list(SCRIPT_FILES)
        if (gothic_root / OPTIONAL_SCRIPT_FILE).is_file():
            files.append(OPTIONAL_SCRIPT_FILE)
    elif layer == "speech":
        files = list(SPEECH_FILES)
    elif layer != "common":
        raise ValueError(f"Unknown archive layer: {layer}")
    body = "\n".join(files)
    return (
        "[BEGINVDF]\n"
        f"Comment=The Reef {version}\n"
        f"BaseDir={gothic_root}\n"
        f"VDFName={mod_path}\n"
        "[FILES]\n"
        f"{body}\n"
        "[EXCLUDE]\n"
        "*.lnk -r\n"
        "*.bak -r\n"
        "*.zip -r\n"
        "[INCLUDE]\n"
        "[ENDVDF]\n"
    )


def resolve_gothic_vdfs(gothic_root: Path) -> Path:
    tool = Path("GothicVDFS") / "GothicVDFS.exe"
    legacy_path = gothic_root / "_work" / "Tools" / tool
    if legacy_path.is_file():
        return legacy_path
    return gothic_root / "tools" / tool


def validate_output_unit_texts(csl: Path) -> None:
    texts: dict[bytes, bytes] = {}
    conflicts: set[bytes] = set()
    unit_name = None
    # Compare raw text so the same check works with Russian and Polish code pages.
    for raw_line in csl.read_bytes().splitlines():
        field, _, value = raw_line.lstrip().partition(b"=string:")
        if field == b"blockName":
            unit_name = value.upper()
        elif field == b"text" and unit_name is not None:
            if texts.setdefault(unit_name, value) != value:
                conflicts.add(unit_name)
            unit_name = None

    if conflicts:
        examples = b", ".join(sorted(conflicts)[:5]).decode("ascii", errors="replace")
        raise RuntimeError(
            f"OutputUnits contain {len(conflicts)} IDs with conflicting text: {csl} ({examples}). "
            "Move the old OU.BIN and OU.CSL aside and rebuild OutputUnits before packaging."
        )


def build_mod_archives(
    config: BuildConfig, gothic_vdfs: Path | None = None, dry_run: bool = False,
    *, metadata: BuildMetadata | None = None,
) -> BuildResult:
    gothic_vdfs = gothic_vdfs or resolve_gothic_vdfs(config.gothic_root)
    if not gothic_vdfs.is_file():
        message = f"GothicVDFS executable not found: {gothic_vdfs}"
        if not dry_run:
            raise FileNotFoundError(message)
        print(f"Warning: {message}", file=sys.stderr)

    validate_referenced_videos(config)
    for variant in config.language_variants:
        print(f"{variant.language}: compiled DAT/OU from {config.gothic_root_for(variant)}")
    if not dry_run:
        sfx_dat = config.gothic_root / Path(COMPILED_SFX_FILE.replace("\\", "/"))
        if not sfx_dat.is_file():
            raise FileNotFoundError(f"Common sound input missing: {sfx_dat}")
        sound_dir = config.gothic_root / Path(COMMON_SOUND_DIR.replace("\\", "/"))
        if not sound_dir.is_dir():
            raise FileNotFoundError(f"Common sound directory missing: {sound_dir}")
        for relative_path in COMMON_REQUIRED_VISUAL_FILES:
            artifact = config.gothic_root / Path(relative_path.replace("\\", "/"))
            if not artifact.is_file():
                raise FileNotFoundError(f"Common visual input missing: {artifact}")
        for root in dict.fromkeys(config.gothic_root_for(variant) for variant in config.language_variants):
            for relative_path in SCRIPT_FILES:
                artifact = root / Path(relative_path.replace("\\", "/"))
                if not artifact.is_file():
                    raise FileNotFoundError(f"Compiled language artifact missing: {artifact}")
            scripts = root / "_work" / "Data" / "Scripts"
            dat = scripts / "_compiled" / "REEF.DAT"
            sources = [path for path in scripts.rglob("*.d") if "_compiled" not in path.parts]
            if sources:
                newest = max(sources, key=lambda path: path.stat().st_mtime_ns)
                if dat.stat().st_mtime_ns <= newest.stat().st_mtime_ns:
                    raise RuntimeError(f"REEF.DAT must be recompiled before packaging: {dat}; newest source: {newest}")
            validate_output_unit_texts(scripts / "Content" / "Cutscene" / "OU.CSL")
    if not dry_run and metadata is None:
        metadata = BuildMetadata.capture(config.repository_root)
    result = prepare_workshop_package(config, metadata)
    for vm_file in result.vm_files:
        command = [str(gothic_vdfs), "-B", str(vm_file)]
        if dry_run:
            print(format_command(command))
        else:
            archive = result.content_root / "Data" / "ModVDF" / vm_file.with_suffix(".mod").name
            previous_mtime = archive.stat().st_mtime_ns if archive.is_file() else None
            subprocess.run(command, check=True)
            if not archive.is_file():
                raise RuntimeError(f"GothicVDFS did not create {archive}")
            built = archive.stat()
            if built.st_size == 0 or built.st_mtime_ns == previous_mtime:
                raise RuntimeError(f"GothicVDFS did not write a fresh archive: {archive}")
    if not dry_run:
        modvdf_dir = result.content_root / "Data" / "ModVDF"
        for legacy_name in ("TheReef_ru.mod", "TheReef_pl.mod"):
            (modvdf_dir / legacy_name).unlink(missing_ok=True)
    return result


def render_upload_command(config: UploadConfig) -> list[str]:
    if config.workshop_id:
        command = [
            str(config.uploader),
            "update",
            f"--game={config.game}",
            f"--mod={config.workshop_id}",
            f"--content={config.content_root}",
            f"--preview={config.preview}",
            f"--modinilanguages={config.languages}",
        ]
        if config.tags:
            command.append(f"--tags={config.tags}")
        if config.change_note:
            command.append(f"--changenote={config.change_note}")
        return command

    return [
        str(config.uploader),
        "publish",
        f"--game={config.game}",
        f"--title={config.title}",
        f"--description={config.description}",
        f"--tags={config.tags}",
        f"--content={config.content_root}",
        f"--preview={config.preview}",
        f"--modinilanguages={config.languages}",
    ]


def upload_workshop(config: UploadConfig, dry_run: bool = True) -> list[str]:
    command = render_upload_command(config)
    if dry_run:
        print(format_command(command))
    else:
        subprocess.run(command, check=True)
    return command


def deploy_workshop(
    build_config: BuildConfig,
    upload_config: UploadConfig,
    gothic_vdfs: Path | None = None,
    dry_run: bool = False,
) -> list[list[str]]:
    gothic_vdfs = gothic_vdfs or resolve_gothic_vdfs(build_config.gothic_root)
    build_result = build_mod_archives(build_config, gothic_vdfs=gothic_vdfs, dry_run=dry_run)
    upload_command = upload_workshop(
        UploadConfig(
            uploader=upload_config.uploader,
            content_root=build_result.content_root,
            preview=upload_config.preview,
            languages=build_result.language_map,
            game=upload_config.game,
            title=upload_config.title,
            description=upload_config.description,
            tags=upload_config.tags,
            workshop_id=upload_config.workshop_id,
            change_note=upload_config.change_note,
        ),
        dry_run=dry_run,
    )
    build_commands = [
        [str(gothic_vdfs), "-B", str(vm_file)]
        for vm_file in build_result.vm_files
    ]
    return [*build_commands, upload_command]


def bind_launcher_language(config: LauncherBindingConfig) -> None:
    text = config.mods_yml.read_text(encoding="utf-8")
    lines = text.splitlines()
    output: list[str] = []
    in_target = False
    saw_target = False
    replaced_language = False

    for line in lines:
        stripped = line.strip()
        if stripped.startswith("- id:"):
            if in_target and not replaced_language:
                output.append(f"  language: {config.language}")
            current_id = stripped.removeprefix("- id:").strip()
            in_target = current_id == config.workshop_id
            saw_target = saw_target or in_target
            replaced_language = False
            output.append(line)
            continue

        if in_target and stripped.startswith("language:"):
            output.append(f"  language: {config.language}")
            replaced_language = True
            continue

        output.append(line)

    if in_target and not replaced_language:
        output.append(f"  language: {config.language}")

    if not saw_target:
        if output and output[-1] != "":
            output.append("")
        output.extend([
            f"- id: {config.workshop_id}",
            "  enabled: true",
            f"  language: {config.language}",
        ])

    config.mods_yml.write_text("\n".join(output) + "\n", encoding="utf-8", newline="\n")


def read_workshop_id(path: Path) -> str:
    data = json.loads(path.read_text(encoding="utf-8"))
    workshop_id = str(data.get("workshopId", "")).strip()
    if not workshop_id:
        raise ValueError(f"Missing workshopId in {path}")
    return workshop_id


def resolve_workshop_id(explicit_id: str | None, local_config: Path) -> str | None:
    if explicit_id:
        return explicit_id
    if local_config.exists():
        return read_workshop_id(local_config)
    return None


def read_text_with_fallback(path: Path) -> str:
    for encoding in ("utf-8-sig", "cp1251"):
        try:
            return path.read_text(encoding=encoding)
        except UnicodeDecodeError:
            continue
    return path.read_text(encoding="utf-8", errors="replace")


def format_command(command: list[str]) -> str:
    return " ".join(quote_arg(arg) for arg in command)


def quote_arg(arg: str) -> str:
    if not arg or any(ch.isspace() for ch in arg):
        return '"' + arg.replace('"', '\\"') + '"'
    return arg


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Build TheReef Steam Workshop staging files.")
    subparsers = parser.add_subparsers(dest="command", required=True)

    prepare = subparsers.add_parser("prepare", help="Create workshop staging files and VDFS .vm manifests.")
    add_build_args(prepare)

    build = subparsers.add_parser("build-mods", help="Create staging files and run GothicVDFS.")
    add_build_args(build)
    build.add_argument("--gothic-vdfs", type=Path, default=None)
    build.add_argument("--dry-run", action="store_true")

    upload = subparsers.add_parser("upload", help="Publish or update the staged Workshop item.")
    upload.add_argument("--uploader", type=Path)
    upload.add_argument("--content", type=Path, default=Path("Tools/Build/out/workshop/Content"))
    upload.add_argument("--preview", type=Path, required=True)
    upload.add_argument("--languages", type=Path, default=Path("Tools/Build/out/workshop/languages.yaml"))
    upload.add_argument("--title", default=DEFAULT_TITLE)
    upload.add_argument("--description", default=DEFAULT_DESCRIPTION)
    upload.add_argument("--tags", default=DEFAULT_TAGS)
    upload.add_argument("--workshop-id", default=None)
    upload.add_argument("--change-note", default=None)
    upload.add_argument("--execute", action="store_true")

    deploy = subparsers.add_parser("deploy", help="Build .mod archives and publish or update Workshop in one command.")
    add_build_args(deploy)
    deploy.add_argument("--gothic-vdfs", type=Path, default=None)
    deploy.add_argument("--uploader", type=Path)
    deploy.add_argument("--preview", type=Path, required=True)
    deploy.add_argument("--title", default=DEFAULT_TITLE)
    deploy.add_argument("--description", default=DEFAULT_DESCRIPTION)
    deploy.add_argument("--tags", default=DEFAULT_TAGS)
    deploy.add_argument("--workshop-id", default=None)
    deploy.add_argument("--local-workshop-config", type=Path, default=Path("Tools/Build/workshop.local.json"))
    deploy.add_argument("--change-note", default=None)
    deploy.add_argument("--dry-run", action="store_true")
    deploy.add_argument("--execute", action="store_true")

    args = parser.parse_args(argv)
    if hasattr(args, "language_gothic_root"):
        args.language_gothic_roots = {}
        known_languages = {variant.language for variant in DEFAULT_LANGUAGE_VARIANTS}
        for mapping in args.language_gothic_root:
            language, separator, root = mapping.partition("=")
            if not separator or not root.strip() or language not in known_languages:
                parser.error(f"invalid --language-gothic-root {mapping!r}, expected LANGUAGE=PATH "
                             f"with one of: {', '.join(sorted(known_languages))}")
            if language in args.language_gothic_roots:
                parser.error(f"duplicate --language-gothic-root for {language}")
            args.language_gothic_roots[language] = Path(root)
    return args


def add_build_args(parser: argparse.ArgumentParser) -> None:
    parser.add_argument("--repository-root", type=Path, default=REPOSITORY_ROOT)
    parser.add_argument("--gothic-root", type=Path)
    parser.add_argument("--staging-root", type=Path, default=None)
    parser.add_argument("--source-ini", type=Path, default=None)
    parser.add_argument(
        "--language-gothic-root", action="append", default=[], metavar="LANGUAGE=PATH",
        help="Gothic tree with compiled DAT/OU for a language. Repeat for multiple languages.",
    )


def polish_gothic_root(repository: Path) -> Path:
    result = subprocess.run(
        ["git", "-C", str(repository), "worktree", "list", "--porcelain", "-z"],
        capture_output=True,
    )
    if result.returncode == 0:
        for entry in result.stdout.decode("utf-8").split("\0\0"):
            path_field, *fields = entry.split("\0")
            if path_field.startswith("worktree ") and "branch refs/heads/main-pl" in fields:
                worktree = Path(path_field.removeprefix("worktree "))
                try:
                    return gothic_root(worktree)
                except ValueError as error:
                    raise ValueError(f"Polish Gothic root for {worktree}: {error}") from error
    raise ValueError(
        "Could not find the main-pl worktree. Check out main-pl in a worktree "
        "or pass --language-gothic-root polish=PATH."
    )


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    try:
        if hasattr(args, "gothic_root") and args.gothic_root is None:
            args.gothic_root = gothic_root(args.repository_root)
        if hasattr(args, "language_gothic_roots") and "polish" not in args.language_gothic_roots:
            args.language_gothic_roots["polish"] = polish_gothic_root(args.repository_root)
        if hasattr(args, "uploader") and args.uploader is None:
            repo = getattr(args, "repository_root", REPOSITORY_ROOT)
            args.uploader = worktree_path(repo, "thereef.workshopUploader")
    except (ValueError, OSError) as error:
        raise SystemExit(str(error)) from error
    if args.command == "prepare":
        result = prepare_workshop_package(
            BuildConfig(
                repository_root=args.repository_root,
                gothic_root=args.gothic_root,
                staging_root=args.staging_root,
                source_ini=args.source_ini,
                language_gothic_roots=args.language_gothic_roots,
            ),
            BuildMetadata.capture(args.repository_root),
        )
        print(result.staging_root)
        return 0
    if args.command == "build-mods":
        build_mod_archives(
            BuildConfig(
                repository_root=args.repository_root,
                gothic_root=args.gothic_root,
                staging_root=args.staging_root,
                source_ini=args.source_ini,
                language_gothic_roots=args.language_gothic_roots,
            ),
            gothic_vdfs=args.gothic_vdfs,
            dry_run=args.dry_run,
        )
        return 0
    if args.command == "upload":
        upload_workshop(
            UploadConfig(
                uploader=args.uploader,
                content_root=args.content,
                preview=args.preview,
                languages=args.languages,
                title=args.title,
                description=args.description,
                tags=args.tags,
                workshop_id=args.workshop_id,
                change_note=args.change_note,
            ),
            dry_run=not args.execute,
        )
        return 0
    if args.command == "deploy":
        build_config = BuildConfig(
            repository_root=args.repository_root,
            gothic_root=args.gothic_root,
            staging_root=args.staging_root,
            source_ini=args.source_ini,
            language_gothic_roots=args.language_gothic_roots,
        )
        staging_root = args.staging_root or args.repository_root / "Tools" / "Build" / "out" / "workshop"
        deploy_workshop(
            build_config,
            UploadConfig(
                uploader=args.uploader,
                content_root=staging_root / "Content",
                preview=args.preview,
                languages=staging_root / "languages.yaml",
                title=args.title,
                description=args.description,
                tags=args.tags,
                workshop_id=resolve_workshop_id(args.workshop_id, args.local_workshop_config),
                change_note=args.change_note,
            ),
            gothic_vdfs=args.gothic_vdfs,
            dry_run=args.dry_run or not args.execute,
        )
        return 0
    raise AssertionError(args.command)


if __name__ == "__main__":
    raise SystemExit(main())
