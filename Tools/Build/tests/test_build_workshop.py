from pathlib import Path
import shutil
from uuid import uuid4

import pytest

from Tools.Build.build_workshop import (
    BuildConfig,
    LauncherBindingConfig,
    UploadConfig,
    bind_launcher_language,
    deploy_workshop,
    find_mod_videos,
    find_referenced_videos,
    parse_args,
    prepare_workshop_package,
    render_upload_command,
    resolve_workshop_id,
    validate_referenced_videos,
)


RUNTIME_ROOT = Path(__file__).parents[1] / "out" / "test-runtime"


def runtime_dir() -> Path:
    root = RUNTIME_ROOT / uuid4().hex
    root.mkdir(parents=True)
    return root


def test_prepare_workshop_package_writes_language_inis_mapping_and_vm():
    tmp_path = runtime_dir()
    repo = tmp_path / "repo"
    gothic = tmp_path / "Gothic"
    staging = tmp_path / "staging"
    try:
        (repo / "Gothic" / "system").mkdir(parents=True)
        (repo / "Gothic" / "system" / "TheReef.ini").write_text(
            "\n".join(
                [
                    "[INFO]",
                    "Title=The Reef",
                    "",
                    "[FILES]",
                    "vdf=GothicGame.mod",
                    "game=Content\\Reef",
                    "outputunits=Content\\Cutscene\\OU",
                    "",
                    "[SETTINGS]",
                    "world=TheReef\\REEFINTRO.zen",
                ]
            ),
            encoding="utf-8",
        )
        mission = (
            repo
            / "Gothic"
            / "_work"
            / "data"
            / "Scripts"
            / "Content"
            / "Story"
            / "Missions"
            / "MIS_Test.d"
        )
        mission.parent.mkdir(parents=True)
        mission.write_text(
            '\n'.join(
                [
                    'func void TestCredits() { PlayVideo("Credits.bik"); };',
                    'func void TestVideo() { PlayVideo("deliver_planks.bik"); };',
                    '',
                ]
            ),
            encoding="cp1251",
        )

        result = prepare_workshop_package(
            BuildConfig(repository_root=repo, gothic_root=gothic, staging_root=staging)
        )

        assert result.content_root == staging / "Content"
        assert (staging / "languages.yaml").read_text(encoding="utf-8") == (
            "russian: TheReef_ru.ini\n"
            "polish: TheReef_pl.ini\n"
        )
        russian_ini = (
            staging / "Content" / "System" / "TheReef_ru.ini"
        ).read_text(encoding="utf-8")
        polish_ini = (
            staging / "Content" / "System" / "TheReef_pl.ini"
        ).read_text(encoding="utf-8")
        assert "Title=The Reef (Russian)" in russian_ini
        assert "Title=The Reef (Polish)" in polish_ini
        assert "vdf=TheReef_Common.mod  TheReef_scripts_ru.mod  TheReef_Speech_ru.mod" in russian_ini
        assert "vdf=TheReef_Common.mod  TheReef_scripts_pl.mod  TheReef_Speech_ru.mod" in polish_ini
        assert "GothicGame.mod" not in russian_ini
        assert "GothicGame.mod" not in polish_ini
        assert result.ini_files == [
            staging / "Content" / "System" / "TheReef_ru.ini",
            staging / "Content" / "System" / "TheReef_pl.ini",
        ]

        vm_text = (staging / "vm" / "TheReef_Common.vm").read_text(encoding="utf-8")
        assert "BaseDir=" + str(gothic) in vm_text
        assert "VDFName=" + str(staging / "Content" / "Data" / "ModVDF" / "TheReef_Common.mod") in vm_text
        assert "_work\\Data\\Worlds\\TheReef\\REEFINTRO.ZEN" in vm_text
        assert "_work\\Data\\Meshes\\_compiled\\RF_*.MRM" in vm_text
        assert "_work\\Data\\Meshes\\_compiled\\DOOR_WOODEN_STATIC.MRM" in vm_text
        assert "_work\\Data\\Textures\\_compiled\\RF*-C.TEX" in vm_text
        assert "_work\\Data\\Video\\deliver_planks.bik" in vm_text
        assert "_work\\Data\\Video\\Credits.bik" not in vm_text
        scripts_text = (staging / "vm" / "TheReef_scripts_ru.vm").read_text(encoding="utf-8")
        assert "_work\\Data\\Scripts\\_compiled\\REEF.DAT" in scripts_text
        assert "_work\\DATA\\Scripts\\Content\\Cutscene\\OU.BIN" in scripts_text
        assert "_work\\DATA\\Scripts\\Content\\Cutscene\\OU.CSL" in scripts_text
        speech_text = (staging / "vm" / "TheReef_Speech_ru.vm").read_text(encoding="utf-8")
        assert "_work\\Data\\Sound\\SPEECH_THEREEF\\*.WAV -r" in speech_text
    finally:
        shutil.rmtree(tmp_path, ignore_errors=True)


def test_video_preflight_requires_playvideo_assets_in_both_source_roots():
    tmp_path = runtime_dir()
    repo = tmp_path / "repo"
    gothic = tmp_path / "Gothic"
    try:
        mission = (
            repo
            / "Gothic"
            / "_work"
            / "data"
            / "Scripts"
            / "Content"
            / "Story"
            / "Missions"
            / "MIS_Test.d"
        )
        mission.parent.mkdir(parents=True)
        mission.write_text(
            '\n'.join(
                [
                    '// PlayVideo("ignored.bik");',
                    'func void TestCredits() { PlayVideo("Credits.bik"); };',
                    'func void TestVideo() { PlayVideo("deliver_planks.bik"); };',
                    '',
                ]
            ),
            encoding="cp1251",
        )
        installed_video = gothic / "_work" / "data" / "Video" / "deliver_planks.bik"
        installed_video.parent.mkdir(parents=True)
        installed_video.write_bytes(b"bik")

        assert find_referenced_videos(repo) == (
            "Credits.bik",
            "deliver_planks.bik",
        )
        assert find_mod_videos(repo) == ("deliver_planks.bik",)
        with pytest.raises(FileNotFoundError, match="repository.*deliver_planks.bik"):
            validate_referenced_videos(
                BuildConfig(repository_root=repo, gothic_root=gothic)
            )

        repository_video = (
            repo / "Gothic" / "_work" / "data" / "Video" / "deliver_planks.bik"
        )
        repository_video.parent.mkdir(parents=True)
        repository_video.write_bytes(b"bik")
        installed_video.unlink()
        with pytest.raises(
            FileNotFoundError,
            match="Gothic build root.*deliver_planks.bik",
        ):
            validate_referenced_videos(
                BuildConfig(repository_root=repo, gothic_root=gothic)
            )

        installed_video.write_bytes(b"bik")
        validate_referenced_videos(
            BuildConfig(repository_root=repo, gothic_root=gothic)
        )
    finally:
        shutil.rmtree(tmp_path, ignore_errors=True)


def test_render_upload_command_uses_publish_or_update():
    tmp_path = runtime_dir()
    uploader = tmp_path / "GothicSteamWorkshopUploader.exe"
    content = tmp_path / "Content"
    preview = tmp_path / "preview.jpg"
    languages = tmp_path / "languages.yaml"
    try:
        publish = render_upload_command(
            UploadConfig(
                uploader=uploader,
                content_root=content,
                preview=preview,
                languages=languages,
                title="The Reef Dev",
                description="Private dev build",
                tags="Standalone",
            )
        )

        assert publish[0] == str(uploader)
        assert publish[1] == "publish"
        assert "--game=g1" in publish
        assert "--title=The Reef Dev" in publish
        assert "--modinilanguages=" + str(languages) in publish

        update = render_upload_command(
            UploadConfig(
                uploader=uploader,
                content_root=content,
                preview=preview,
                languages=languages,
                workshop_id="123",
                change_note="dev build",
            )
        )

        assert update[1] == "update"
        assert "--mod=123" in update
        assert "--changenote=dev build" in update
        assert "--modinilanguages=" + str(languages) in update
        assert not any(arg.startswith("--title=") for arg in update)
    finally:
        shutil.rmtree(tmp_path, ignore_errors=True)


def test_workshop_cli_exposes_packaging_and_upload_without_launcher_state():
    commands = parse_args(["prepare"])._get_kwargs()
    assert ("command", "prepare") in commands

    upload = parse_args(["upload", "--preview", "preview.jpg"])
    assert upload.command == "upload"
    assert not hasattr(upload, "mods_yml")

    try:
        parse_args(["bind-language"])
    except SystemExit:
        pass
    else:
        raise AssertionError("bind-language should not be a public build command")


def test_deploy_cli_keeps_build_and_upload_available_and_adds_combined_command():
    build = parse_args(["build-mods", "--dry-run"])
    assert build.command == "build-mods"

    upload = parse_args(["upload", "--preview", "preview.jpg"])
    assert upload.command == "upload"

    deploy = parse_args(["deploy", "--preview", "preview.jpg", "--dry-run"])
    assert deploy.command == "deploy"
    assert deploy.dry_run
    assert deploy.local_workshop_config == Path("Tools/Build/workshop.local.json")


def test_resolve_workshop_id_prefers_explicit_id_then_local_config():
    tmp_path = runtime_dir()
    local_config = tmp_path / "workshop.local.json"
    try:
        local_config.write_text('{"workshopId": "3759575318"}', encoding="utf-8")

        assert resolve_workshop_id("123", local_config) == "123"
        assert resolve_workshop_id("", local_config) == "3759575318"
        assert resolve_workshop_id(None, local_config) == "3759575318"
        assert resolve_workshop_id("", tmp_path / "missing.json") is None
    finally:
        shutil.rmtree(tmp_path, ignore_errors=True)


def test_deploy_workshop_dry_run_builds_mods_then_updates_workshop_item(capsys):
    tmp_path = runtime_dir()
    repo = tmp_path / "repo"
    gothic = tmp_path / "Gothic"
    staging = tmp_path / "staging"
    uploader = tmp_path / "GothicSteamWorkshopUploader.exe"
    preview = tmp_path / "preview.jpg"
    gothic_vdfs = tmp_path / "GothicVDFS.exe"
    try:
        (repo / "Gothic" / "system").mkdir(parents=True)
        (repo / "Gothic" / "system" / "TheReef.ini").write_text(
            "[INFO]\nTitle=The Reef\n\n[FILES]\nvdf=GothicGame.mod\n",
            encoding="utf-8",
        )
        preview.write_bytes(b"jpg")

        deploy_workshop(
            BuildConfig(repository_root=repo, gothic_root=gothic, staging_root=staging),
            UploadConfig(
                uploader=uploader,
                content_root=staging / "Content",
                preview=preview,
                languages=staging / "languages.yaml",
                workshop_id="3759575318",
                change_note="dev build",
            ),
            gothic_vdfs=gothic_vdfs,
            dry_run=True,
        )

        output = capsys.readouterr().out
        assert output.index("GothicVDFS.exe") < output.index("GothicSteamWorkshopUploader.exe")
        assert "update --game=g1 --mod=3759575318" in output
        assert '"--changenote=dev build"' in output
    finally:
        shutil.rmtree(tmp_path, ignore_errors=True)


def test_bind_launcher_language_sets_russian_for_existing_workshop_item():
    tmp_path = runtime_dir()
    mods_yml = tmp_path / "mods.yml"
    try:
        mods_yml.write_text(
            "\n".join(
                [
                    "- id: 2787491081",
                    "  enabled: true",
                    '  language: ""',
                    "- id: 3759575318",
                    "  enabled: true",
                    '  language: ""',
                    "",
                ]
            ),
            encoding="utf-8",
        )

        bind_launcher_language(
            LauncherBindingConfig(
                mods_yml=mods_yml,
                workshop_id="3759575318",
                language="russian",
            )
        )

        assert mods_yml.read_text(encoding="utf-8") == "\n".join(
            [
                "- id: 2787491081",
                "  enabled: true",
                '  language: ""',
                "- id: 3759575318",
                "  enabled: true",
                "  language: russian",
                "",
            ]
        )
    finally:
        shutil.rmtree(tmp_path, ignore_errors=True)
