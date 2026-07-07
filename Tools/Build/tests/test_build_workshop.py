from pathlib import Path
import shutil
from uuid import uuid4

from Tools.Build.build_workshop import (
    BuildConfig,
    LauncherBindingConfig,
    UploadConfig,
    bind_launcher_language,
    parse_args,
    prepare_workshop_package,
    render_upload_command,
)


RUNTIME_ROOT = Path(__file__).parents[1] / "out" / "test-runtime"


def runtime_dir() -> Path:
    root = RUNTIME_ROOT / uuid4().hex
    root.mkdir(parents=True)
    return root


def test_prepare_workshop_package_writes_ini_language_mapping_and_vm():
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

        result = prepare_workshop_package(
            BuildConfig(repository_root=repo, gothic_root=gothic, staging_root=staging)
        )

        assert result.content_root == staging / "Content"
        assert (staging / "languages.yaml").read_text(encoding="utf-8") == (
            "russian: TheReef_ru.ini\n"
        )
        generated_ini = (
            staging / "Content" / "System" / "TheReef_ru.ini"
        ).read_text(encoding="utf-8")
        assert "Title=The Reef (Russian)" in generated_ini
        assert "vdf=TheReef_ru.mod" in generated_ini
        assert "GothicGame.mod" not in generated_ini

        vm_text = result.vm_files[0].read_text(encoding="utf-8")
        assert "BaseDir=" + str(gothic) in vm_text
        assert "VDFName=" + str(staging / "Content" / "Data" / "ModVDF" / "TheReef_ru.mod") in vm_text
        assert "_work\\Data\\Scripts\\_compiled\\REEF.DAT" in vm_text
        assert "_work\\Data\\Worlds\\TheReef\\REEFINTRO.ZEN" in vm_text
        assert "_work\\Data\\Meshes\\_compiled\\RF_*.MRM" in vm_text
        assert "_work\\Data\\Meshes\\_compiled\\DOOR_WOODEN_STATIC.MRM" in vm_text
        assert "_work\\Data\\Textures\\_compiled\\RF*-C.TEX" in vm_text
        assert "_work\\DATA\\Scripts\\Content\\Cutscene\\OU.BIN" in vm_text
        assert "_work\\DATA\\Scripts\\Content\\Cutscene\\OU.CSL" in vm_text
        assert "_work\\Data\\Sound\\SPEECH_THEREEF\\*.WAV -r" in vm_text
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
