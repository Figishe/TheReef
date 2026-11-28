"""Build the standalone TheReef installer from compiled Gothic assets."""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import shutil
import subprocess
from pathlib import Path, PureWindowsPath
from tempfile import TemporaryDirectory

from Tools.Build.build_workshop import (
    COMMON_MOD,
    DEFAULT_LANGUAGE_VARIANTS,
    SPEECH_MOD,
    BuildConfig,
    BuildMetadata,
    build_mod_archives,
    find_mod_videos,
    render_language_ini,
    stage_language_description,
)


from Tools.Setup.gothic_installation import gothic_root


BUILD_DIR = Path(__file__).resolve().parent
REPOSITORY_ROOT = BUILD_DIR.parent.parent
ARCHIVE_NAMES = (COMMON_MOD, SPEECH_MOD, *(v.script_archive for v in DEFAULT_LANGUAGE_VARIANTS))
MODVDF_DIR = Path("Data") / "ModVDF"


def find_iscc() -> Path:
    candidates = [BUILD_DIR / "out" / "inno" / "ISCC.exe"]
    if path := shutil.which("ISCC.exe"):
        candidates.append(Path(path))
    for variable in ("ProgramFiles", "ProgramFiles(x86)", "LOCALAPPDATA"):
        if root := os.environ.get(variable):
            base = Path(root)
            if variable == "LOCALAPPDATA":
                base /= "Programs"
            candidates.extend(base / f"Inno Setup {major}" / "ISCC.exe" for major in (7, 6))
    for path in candidates:
        if path.is_file():
            return path
    raise FileNotFoundError("ISCC.exe not found. Install Inno Setup or pass --iscc.")


def compile_installer(
    iscc: Path, version: str, content: Path, gothic_root: Path, output_dir: Path,
    metadata: BuildMetadata,
) -> Path:
    source_ini = REPOSITORY_ROOT / "Gothic" / "system" / "TheReef.ini"
    system_dir = content / "System"
    archives = content / MODVDF_DIR
    system_dir.mkdir(parents=True, exist_ok=True)
    for name in ARCHIVE_NAMES:
        if (archives / name).stat().st_size == 0:
            raise ValueError(f"Empty mod archive: {archives / name}")

    common_name = f"TheReef_Standalone_{COMMON_MOD.removeprefix('TheReef_')}"
    speech_name = f"TheReef_Standalone_{SPEECH_MOD.removeprefix('TheReef_')}"
    # The installer uses a separate set of names in Gothic's shared directories.
    for variant in DEFAULT_LANGUAGE_VARIANTS:
        script_name = f"TheReef_Standalone_{variant.script_archive.removeprefix('TheReef_')}"
        no_speech_ini = f"{Path(variant.ini_name).stem}_no_speech.ini"
        suffix = Path(variant.ini_name).with_suffix(".rtf").name.removeprefix("TheReef_")
        description = stage_language_description(
            REPOSITORY_ROOT, system_dir, variant, filename=f"TheReef_Standalone_{suffix}",
        )
        for ini_name, mods in (
            (variant.ini_name, (common_name, script_name, speech_name)),
            (no_speech_ini, (common_name, script_name)),
        ):
            ini = render_language_ini(
                source_ini, "  ".join(mods), variant.title, metadata, description=description,
            )
            (system_dir / ini_name).write_text(
                ini.replace("Icon=TheReef.ico\n", "Icon=TheReef_Standalone.ico\n"),
                encoding="cp1251", newline="\r\n",
            )
    shutil.copyfile(source_ini.with_name("TheReef.ico"), system_dir / "TheReef_Standalone.ico")
    for reference in find_mod_videos(REPOSITORY_ROOT):
        relative = Path(*PureWindowsPath(reference).parts)
        source = gothic_root / "_work" / "Data" / "Video" / relative
        target = content / "_work" / "Data" / "Video" / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
    for name in ("LICENSE.md", "THIRD_PARTY.md"):
        shutil.copyfile(REPOSITORY_ROOT / name, content / name)
    shutil.copytree(REPOSITORY_ROOT / "LICENSES", content / "LICENSES", dirs_exist_ok=True)

    output_dir.mkdir(parents=True, exist_ok=True)
    stem = "Gothic-TheReef-Setup"
    subprocess.run([
        str(iscc), f"/DReleaseVersion={version}", f"/DPayloadDir={content.resolve()}",
        f"/O{output_dir.resolve()}", f"/F{stem}", str(BUILD_DIR / "TheReef.iss"),
    ], check=True)
    setup = output_dir / f"{stem}.exe"
    with setup.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    setup.with_suffix(".exe.sha256").write_text(f"{digest}  {setup.name}\n", encoding="ascii")
    return setup.resolve()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", required=True)
    parser.add_argument("--gothic-root", type=Path)
    parser.add_argument("--ru-root", type=Path, default=REPOSITORY_ROOT / "Gothic")
    parser.add_argument("--pl-root", type=Path, default=REPOSITORY_ROOT / ".worktrees/main-pl/Gothic")
    parser.add_argument("--iscc", type=Path)
    parser.add_argument("--output-dir", type=Path, default=BUILD_DIR / "out" / "standalone")
    parser.add_argument(
        "--reuse-archives", nargs="?", type=Path, const=True, metavar="MODVDF_DIR",
        help="Use the most recently saved archive set, or import a set from MODVDF_DIR.",
    )
    args = parser.parse_args()
    if args.gothic_root is None:
        try:
            args.gothic_root = gothic_root(REPOSITORY_ROOT)
        except (ValueError, OSError) as error:
            parser.error(str(error))
    if not re.fullmatch(r"[0-9][0-9A-Za-z.-]*", args.version):
        parser.error("--version must start with a digit and contain only letters, digits, dots or hyphens")

    iscc = args.iscc.resolve() if args.iscc else find_iscc()
    args.output_dir.mkdir(parents=True, exist_ok=True)
    cache_dir = args.output_dir / "archives"
    reuse_latest = args.reuse_archives is True
    archive_source = args.reuse_archives
    if reuse_latest:
        snapshots = [path for path in cache_dir.glob("*") if path.is_dir()]
        if not snapshots:
            parser.error("No saved archives. Build once without --reuse-archives or pass a ModVDF directory.")
        archive_source = max(snapshots, key=lambda path: path.stat().st_mtime_ns)

    metadata = BuildMetadata.capture(REPOSITORY_ROOT)
    with TemporaryDirectory(prefix="staging-", dir=args.output_dir) as staging_dir:
        staging = Path(staging_dir)
        if archive_source is None:
            config = BuildConfig(
                repository_root=REPOSITORY_ROOT,
                gothic_root=args.gothic_root,
                staging_root=staging,
                language_gothic_roots={"russian": args.ru_root, "polish": args.pl_root},
                loose_videos=True,
                version=args.version,
            )
            content = build_mod_archives(config, metadata=metadata).content_root
        else:
            print(f"Reusing mod archives from {archive_source.resolve()}", flush=True)
            content = staging / "Content"
            (content / MODVDF_DIR).mkdir(parents=True)
            for name in ARCHIVE_NAMES:
                shutil.copyfile(archive_source / name, content / MODVDF_DIR / name)

        setup = compile_installer(iscc, args.version, content, args.gothic_root, args.output_dir, metadata)
        if not reuse_latest:
            cache_dir.mkdir(exist_ok=True)
            (content / MODVDF_DIR).rename(cache_dir / staging.name)
        print(setup)


if __name__ == "__main__":
    main()
