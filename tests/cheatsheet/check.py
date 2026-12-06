"""Run a short cheatsheet check on Wayland with temporary shell config and state."""
from pathlib import Path
import os
import json
import subprocess
import tempfile


repo = Path(__file__).resolve().parents[2]
with tempfile.TemporaryDirectory(prefix="end4-cheatsheet-check-") as directory:
    temp = Path(directory)
    for name in ("modules", "services", "GlobalStates.qml", "assets", "translations", "scripts", "defaults"):
        (temp / name).symlink_to(repo / name)
    for name in ("config", "state", "cache"):
        (temp / name).mkdir()
    (temp / "config/illogical-impulse").mkdir()
    (temp / "state/quickshell").mkdir()
    (temp / "state/quickshell/states.json").write_text(json.dumps({"cheatsheet": {"tabIndex": 1}}))
    (temp / "config/hypr").symlink_to(repo / "config/hypr")
    configuration = json.loads((repo / "config/illogical-impulse/config.json").read_text())
    configuration["cheatsheet"] = {"typingTest": {"sounds": {"enable": False}}}
    widgets = configuration["background"]["widgets"]
    for key, entry in widgets.items():
        if isinstance(entry, dict) and "enable" in entry:
            entry["enable"] = key == "battery"
    widgets["battery"].update(x=24, y=24)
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
    assert not any(error in output for error in ("TypeError:", "ReferenceError:", "Cannot assign", "is not a type", "Binding loop")), "Cheatsheet runtime error"
    assert result.returncode == 0, f"Quickshell exited with {result.returncode}"
    assert "FAIL:" not in output, "Cheatsheet assertion failed"
    assert "CHEATSHEET CHECK PASSED" in output, "Cheatsheet check did not finish"
