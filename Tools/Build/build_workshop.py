from __future__ import annotations

import argparse
import json
import subprocess
from dataclasses import dataclass
from pathlib import Path


DEFAULT_GOTHIC_ROOT = Path(r"C:\Program Files (x86)\Steam\steamapps\common\Gothic")
DEFAULT_TITLE = "The Reef Dev"
DEFAULT_DESCRIPTION = "Private dev build"
DEFAULT_TAGS = "Standalone"


@dataclass(frozen=True)
class BuildConfig:
    repository_root: Path
    gothic_root: Path = DEFAULT_GOTHIC_ROOT
    staging_root: Path | None = None
    language: str = "russian"
    ini_name: str = "TheReef_ru.ini"
    mod_name: str = "TheReef_ru.mod"
    source_ini: Path | None = None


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


def prepare_workshop_package(config: BuildConfig) -> BuildResult:
    repository_root = config.repository_root.resolve()
    staging_root = (config.staging_root or repository_root / "Tools" / "Build" / "out" / "workshop").resolve()
    content_root = staging_root / "Content"
    modvdf_dir = content_root / "Data" / "ModVDF"
    system_dir = content_root / "System"
    vm_dir = staging_root / "vm"

    modvdf_dir.mkdir(parents=True, exist_ok=True)
    system_dir.mkdir(parents=True, exist_ok=True)
    vm_dir.mkdir(parents=True, exist_ok=True)

    source_ini = config.source_ini or repository_root / "Gothic" / "system" / "TheReef.ini"
    generated_ini = system_dir / config.ini_name
    generated_ini.write_text(
        render_language_ini(source_ini, config.mod_name),
        encoding="cp1251",
        newline="\r\n",
    )

    language_map = staging_root / "languages.yaml"
    language_map.write_text(
        f"{config.language}: {config.ini_name}\n",
        encoding="utf-8",
        newline="\n",
    )

    vm_path = vm_dir / f"{Path(config.mod_name).stem}.vm"
    vm_path.write_text(
        render_vm(config.gothic_root.resolve(), modvdf_dir / config.mod_name),
        encoding="utf-8",
        newline="\r\n",
    )

    return BuildResult(
        staging_root=staging_root,
        content_root=content_root,
        language_map=language_map,
        ini_files=[generated_ini],
        vm_files=[vm_path],
    )


def render_language_ini(source_ini: Path, mod_name: str) -> str:
    text = read_text_with_fallback(source_ini)
    lines = text.splitlines()
    rendered: list[str] = []
    in_info = False
    in_files = False
    saw_title = False
    saw_vdf = False

    for line in lines:
        stripped = line.strip()
        section = stripped.lower()
        if section.startswith("[") and section.endswith("]"):
            if in_info and not saw_title:
                rendered.append("Title=The Reef (Russian)")
            if in_files and not saw_vdf:
                rendered.append(f"vdf={mod_name}")
            in_info = section == "[info]"
            in_files = section == "[files]"
            saw_title = False if in_info else saw_title
            saw_vdf = False if in_files else saw_vdf
            rendered.append(line)
            continue

        if in_info and stripped.lower().startswith("title="):
            rendered.append("Title=The Reef (Russian)")
            saw_title = True
            continue
        if in_files and stripped.lower().startswith("vdf="):
            rendered.append(f"vdf={mod_name}")
            saw_vdf = True
            continue

        rendered.append(line)

    if in_info and not saw_title:
        rendered.append("Title=The Reef (Russian)")
    if in_files and not saw_vdf:
        rendered.append(f"vdf={mod_name}")

    return "\n".join(rendered).rstrip() + "\n"


def render_vm(gothic_root: Path, mod_path: Path) -> str:
    files = [
        r"_work\Data\Scripts\_compiled\REEF.DAT",
        r"_work\Data\Scripts\_compiled\OUINFO.INF",
        r"_work\Data\Worlds\TheReef\REEFINTRO.ZEN",
        r"_work\Data\Worlds\TheReef\REEFCOAST.ZEN",
        r"_work\Data\Meshes\_compiled\RF_*.MRM",
        r"_work\Data\Meshes\_compiled\DOOR_WOODEN_STATIC.MRM",
        r"_work\Data\Meshes\_compiled\RF_*.MSH",
        r"_work\Data\Textures\_compiled\RF*-C.TEX",
        r"_work\Data\Textures\_compiled\ITRF*-C.TEX",
        r"_work\Data\Anims\_compiled\COAST_WAVE*.*",
        r"_work\DATA\Scripts\Content\Cutscene\OU.BIN",
        r"_work\DATA\Scripts\Content\Cutscene\OU.CSL",
        r"_work\Data\Sound\SPEECH_THEREEF\*.WAV -r",
    ]
    body = "\n".join(files)
    return (
        "[BEGINVDF]\n"
        "Comment=The Reef Steam Workshop dev build\n"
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


def build_mod_archives(config: BuildConfig, gothic_vdfs: Path | None = None, dry_run: bool = False) -> BuildResult:
    result = prepare_workshop_package(config)
    gothic_vdfs = gothic_vdfs or config.gothic_root / "_work" / "Tools" / "GothicVDFS" / "GothicVDFS.exe"
    for vm_file in result.vm_files:
        command = [str(gothic_vdfs), "-B", str(vm_file)]
        if dry_run:
            print(format_command(command))
        else:
            subprocess.run(command, check=True)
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
    upload.add_argument("--uploader", type=Path, default=DEFAULT_GOTHIC_ROOT / "launcher" / "GothicSteamWorkshopUploader.exe")
    upload.add_argument("--content", type=Path, default=Path("Tools/Build/out/workshop/Content"))
    upload.add_argument("--preview", type=Path, required=True)
    upload.add_argument("--languages", type=Path, default=Path("Tools/Build/out/workshop/languages.yaml"))
    upload.add_argument("--title", default=DEFAULT_TITLE)
    upload.add_argument("--description", default=DEFAULT_DESCRIPTION)
    upload.add_argument("--tags", default=DEFAULT_TAGS)
    upload.add_argument("--workshop-id", default=None)
    upload.add_argument("--change-note", default=None)
    upload.add_argument("--execute", action="store_true")

    return parser.parse_args(argv)


def add_build_args(parser: argparse.ArgumentParser) -> None:
    parser.add_argument("--repository-root", type=Path, default=Path.cwd())
    parser.add_argument("--gothic-root", type=Path, default=DEFAULT_GOTHIC_ROOT)
    parser.add_argument("--staging-root", type=Path, default=None)
    parser.add_argument("--source-ini", type=Path, default=None)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    if args.command == "prepare":
        result = prepare_workshop_package(
            BuildConfig(
                repository_root=args.repository_root,
                gothic_root=args.gothic_root,
                staging_root=args.staging_root,
                source_ini=args.source_ini,
            )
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
    raise AssertionError(args.command)


if __name__ == "__main__":
    raise SystemExit(main())
