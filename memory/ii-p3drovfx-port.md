# ii tools and shell views

The phone port comes from `ii-p3drovfx` at `9b30dad6d`. Phone is registered in `services/SettingsPages.qml`. Its settings and diagnostics live under `modules/settings/configs/devices`. The left sidebar hosts the Phone tab and its peripheral pages. `KdeConnectService` selects the active backend, and `IiLinkService` manages the source-matched Rust helper. Existing ii tools state uses the XDG state directory under `quickshell/user/iilink`.

The default Super launcher is grouped search through `GlobalStates.openAppLauncher()` and `modules/ii/overview`. The Overview shortcut still opens the workspace view. The App launcher settings retain the Clover and Omnitrix skins as selectable alternatives.

The cheatsheet uses this fork’s original keybind cards and typing test.
