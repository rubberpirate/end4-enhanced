# ii tools and shell views

The phone port comes from `ii-p3drovfx` at `9b30dad6d`. Phone is registered in `services/SettingsPages.qml`. Its settings and diagnostics live under `modules/settings/configs/devices`. The left sidebar hosts the Phone tab and its peripheral pages. `KdeConnectService` selects the active backend, and `IiLinkService` manages the source-matched Rust helper. Existing ii tools state uses the XDG state directory under `quickshell/user/iilink`.

USB transport, the web companion, and phone service fixes were refreshed from `bdea8bc54`. `IiLinkUsbService` manages the ADB reverse, and `IiWebService` serves the bundle in `scripts/iiLink/web` through the matching Rust helper. Shell-side pairing and notification changes preserve the selected-device biometric rule and the existing Phone layout. The web companion and web password unlock are opt-in.

The default Super launcher is grouped search through `GlobalStates.openAppLauncher()` and `modules/ii/overview`. The Overview shortcut still opens the workspace view. The App launcher settings retain the Clover and Omnitrix skins as selectable alternatives.

The cheatsheet uses this fork’s original keybind cards and typing test.
