"""Run with Python 3.11+ from the repository root. No desktop required."""
import os
from pathlib import Path
import subprocess
import tempfile
import tomllib

repo = Path.cwd()
source = repo / ".config/yavaos"
with tempfile.TemporaryDirectory() as tmp:
    home = Path(tmp)
    root = home / ".config/yavaos"
    current = root / "current"
    current.mkdir(parents=True)
    (current / "background").touch()
    for folder in ("appearance", "themed"):
        (root / folder).symlink_to(source / folder)
    # Omit large artwork. Keep theme-specific templates and Lua overrides.
    for theme in (source / "themes").iterdir():
        target = root / "themes" / theme.name
        target.mkdir(parents=True)
        for file in theme.iterdir():
            if file.suffix in (".toml", ".lua", ".conf"):
                (target / file.name).write_bytes(file.read_bytes())
    for name in ("hyprctl", "yavaos-shell"):
        (home / name).symlink_to("/bin/true")
    env = dict(HOME=tmp, PATH=f"{home}:{repo}/.local/bin:/usr/bin:/bin",
               XDG_STATE_HOME=f"{home}/.local/state")
    def run(*args, check=True):
        return subprocess.run(args, env=env, check=check)

    active = current / "theme"
    run("yavaos-theme-set", "yava-midnight")
    assert run("yavaos-appearance", "../bad", check=False).returncode == 2
    assert (active / "appearance.name").read_text().strip() == "glass"
    for name in ("minimal", "material", "glass"):
        run("yavaos-appearance", name)
        preset = tomllib.loads((root / f"appearance/{name}.toml").read_text())
        for theme in (root / "themes").iterdir():
            run("yavaos-theme-set", theme.name)
            assert (active / "appearance.name").read_text().strip() == name
            shell = tomllib.loads((active / "shell.toml").read_text())
            assert shell["bar"]["background"].startswith("#")
            for section, values in preset.items():
                if section == "window":
                    lua = (active / "appearance.lua").read_text()
                    for key, value in values.items():
                        assert f"{key} = {str(value).lower()}," in lua
                else:
                    assert values.items() <= shell[section].items()
        print(name, "passed")
