"""Check desktop widget blur and Ducky on Wayland using temporary config/state."""
from pathlib import Path
import os
import json
import subprocess
import tempfile


repo = Path(__file__).resolve().parents[2]
with tempfile.TemporaryDirectory(prefix="end4-widgets-check-") as directory:
    temp = Path(directory)
    for name in ("modules", "services", "GlobalStates.qml", "assets", "translations", "scripts"):
        (temp / name).symlink_to(repo / name)
    for name in ("config", "state", "cache"):
        (temp / name).mkdir()
    (temp / "config/illogical-impulse").mkdir()
    configuration = json.loads((repo / "config/illogical-impulse/config.json").read_text())
    widgets = configuration["background"]["widgets"]
    for key in ("github", "devices", "screentime", "ducky", "imageCard", "timers"):
        widgets.setdefault(key, {"enable": True})
    for key, entry in widgets.items():
        if isinstance(entry, dict) and "enable" in entry:
            entry["enable"] = key in {
                "github", "devices", "screentime", "ducky", "battery",
                "customImage", "imageCard", "clock", "timers", "worldClock",
            }
            entry.update(x=24, y=24, placementStrategy="free")
    for key, x, y in [("github", 20, 20), ("devices", 20, 190),
                      ("screentime", 310, 190), ("ducky", 600, 190),
                      ("battery", 900, 190), ("clock", 20, 470),
                      ("customImage", 350, 470), ("imageCard", 600, 470),
                      ("timers", 900, 470), ("worldClock", 670, 20)]:
        widgets[key].update(x=x, y=y)
    widgets["clock"].update(style="daily")
    widgets["clock"].setdefault("daily", {})["variant"] = "bold"
    widgets["blurWidgets"] = True
    widgets.setdefault("glass", {})["enable"] = False
    configuration["background"]["screenList"] = []
    (temp / "config/illogical-impulse/config.json").write_bytes(
        json.dumps(configuration).encode()
    )
    (temp / "shell.qml").symlink_to(Path(__file__).with_name("check.qml"))
    environment = os.environ | {
        "QT_QPA_PLATFORM": "wayland",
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
    assert "FAIL:" not in output, "Desktop widget assertion failed"
    assert "DESKTOP WIDGETS CHECK PASSED" in output, "Desktop widget check did not finish"
