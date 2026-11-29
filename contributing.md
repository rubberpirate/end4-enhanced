# Contributing

Thanks for helping improve end4-enhanced. Keep changes focused and preserve the
existing shell's appearance and behavior outside the feature you are changing.

## Getting started

This is a Quickshell desktop configuration. Use a Linux Wayland session with the
illogical-impulse dependencies installed; see [README.md](README.md) for setup.
Clone your fork and run it explicitly from the checkout:

```bash
qs -p /absolute/path/to/end4-enhanced
```

A full shell starts desktop services. Use a separate test session when running it
alongside your usual shell. Back up your configuration before trying changes.

## Where changes belong

- `modules/ii/`: desktop UI, launcher, settings, bar, and sidebars.
- `modules/common/`: shared components, configuration schema, and appearance.
- `services/`: shared state and integrations.
- `scripts/`: helpers launched by the shell.
- `config/illogical-impulse/config.json`: shipped configuration defaults.
- `translations/`: localized strings and translation tools.
- `tests/`: isolated checks and regression tests.

Follow the surrounding QML style. Use `Appearance` for fonts, colors, spacing,
and rounding, and `Translation.tr()` for user-facing strings. Reuse existing
components and services before adding dependencies. Add configuration properties
to `modules/common/Config.qml` and keep shipped defaults consistent.

Desktop widgets inherit `AbstractBackgroundWidget` and receive `wallpaperItem`
from `WidgetsLoader`. Use `WidgetCard { widget: root }` for card backgrounds so
blur, glass, and shadows follow the shared settings. Customize `solidColor` and
`tint` instead of overriding `color`, which would hide the transparent backdrop.
For custom shapes, mask `FastBlurred` to the existing silhouette. Keep text,
stickers, images, and animations sharp; blur applies to their backgrounds.

Use shell services and `GlobalStates` for internal actions. Do not pass compositor
configuration syntax to a runtime dispatcher or depend on one machine's paths,
monitor names, user scripts, or wallpaper collection. Keep assets in the repository
and resolve paths relative to their component or with `Quickshell.shellPath()`.

## Checking your change

Start with:

```bash
git diff --check
```

Run the relevant checks in a Wayland session with Quickshell installed. These
checks use temporary configuration, state, and cache folders and briefly show
isolated windows:

```bash
python3 tests/launcher/check.py
python3 tests/launcher/check.py --skin omnitrix
python3 tests/battery/check.py
python3 tests/desktop_widgets/check.py
python3 tests/cheatsheet/check.py
```

For icon-theme helpers, run:

```bash
python3 -m unittest discover -s tests/icon_theme_manager
```

Check affected UI with blur and glass enabled and disabled, locked and unlocked
widget positions, and each supported size/layout. For launcher or wallpaper
changes, check both skins, both dashboard and default settings, and a secondary
monitor when available. Test with the bundled defaults as well as your own config.
Never include credentials, private paths, or personal state in a commit.

## Sending a pull request

Explain the problem, the resulting behavior, and which checks you ran. Include
before/after screenshots for visual changes and reproduction steps for bugs,
including Quickshell version, compositor, settings style, and launcher skin when
relevant. State any checks that could not be run. Keep unrelated formatting and
configuration changes out of the pull request.

Preserve upstream credits and licenses. The Nebula-derived launcher files have
additional attribution and AGPL-3.0 terms documented in
[the launcher notes](modules/ii/launcher/README.md).
