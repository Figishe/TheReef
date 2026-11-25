"""Read a game installation or publication tool from local worktree configuration."""

from pathlib import Path
import subprocess


def worktree_path(repository: Path, key: str) -> Path:
    command = ["git", "-C", str(repository), "config"]
    enabled = subprocess.run(
        [*command, "--local", "--type=bool", "--get", "extensions.worktreeConfig"],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE,
    )
    if enabled.returncode != 0 or enabled.stdout.strip() != b"true":
        raise ValueError("Enable per-worktree configuration with: git config --local extensions.worktreeConfig true")
    result = subprocess.run(
        [*command, "--worktree", "--get", key],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE,
    )
    if result.returncode != 0 or not result.stdout.strip():
        raise ValueError("Set the path for this worktree with: git config --worktree {} PATH".format(key))
    path = Path(result.stdout.decode("utf-8").rstrip("\r\n"))
    if not path.is_absolute():
        raise ValueError("Expected an absolute path for {}: {}".format(key, path))
    return path


def gothic_root(repository: Path) -> Path:
    root = worktree_path(repository, "thereef.gothicRoot")
    if not (root / "System" / "Gothic.exe").is_file():
        raise ValueError("System/Gothic.exe was not found in {}".format(root))
    return root
