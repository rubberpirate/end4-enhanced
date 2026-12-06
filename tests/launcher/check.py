"""Run a short launcher check on Wayland with temporary shell config and state."""
from pathlib import Path
import os
import argparse
import json
import subprocess
import tempfile


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--skin", choices=("clover", "omnitrix"), default="clover")
args = parser.parse_args()
repo = Path(__file__).resolve().parents[2]
with tempfile.TemporaryDirectory(prefix="end4-launcher-check-") as directory:
    temp = Path(directory)
    for name in ("modules", "services", "GlobalStates.qml", "assets", "translations", "scripts"):
        (temp / name).symlink_to(repo / name)
    for name in ("config", "state", "cache"):
        (temp / name).mkdir()
    (temp / "config/illogical-impulse").mkdir()
    configuration = json.loads((repo / "config/illogical-impulse/config.json").read_text())
    configuration["launcher"]["groupedSearch"] = False
    configuration["launcher"]["skin"] = args.skin
    (temp / "config/illogical-impulse/config.json").write_text(json.dumps(configuration))
    wallpapers = temp / "wallpapers"
    wallpapers.mkdir()
    for index in range(12):
        (wallpapers / f"wallpaper {index:02}.svg").write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" width="320" height="180"><rect width="320" height="180" fill="hsl({index * 25},60%,40%)"/></svg>'
        )
    (temp / "shell.qml").symlink_to(Path(__file__).with_name("omnitrix.qml" if args.skin == "omnitrix" else "check.qml"))
    environment = os.environ | {
        "QT_QPA_PLATFORM": "wayland",
        "LAUNCHER_TEST_WALLPAPERS": str(wallpapers),
        "XDG_CONFIG_HOME": str(temp / "config"),
        "XDG_STATE_HOME": str(temp / "state"),
        "XDG_CACHE_HOME": str(temp / "cache"),
    }
    result = subprocess.run(
        ["qs", "--no-color", "-p", str(temp)],
        env=environment, capture_output=True, text=True, timeout=20,
    )
    output = result.stdout + result.stderr
    print(output, end="")
    assert result.returncode == 0, f"Quickshell exited with {result.returncode}"
    assert "FAIL:" not in output, "Launcher assertion failed"
    assert "LAUNCHER CHECK PASSED" in output, "Launcher check did not finish"
