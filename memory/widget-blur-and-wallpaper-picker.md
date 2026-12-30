# Widget backgrounds and launcher wallpaper picker

Desktop widget cards use `modules/common/widgets/WidgetCard.qml`. Set `widget`
to the owning `AbstractBackgroundWidget`; it supplies the wallpaper texture and
position. Use `solidColor` for the non-blurred fill and `tint` for blur. Overriding
`color` can paint an opaque fill under the effect. Glass takes precedence over
blur when both are enabled. Shape widgets mask `FastBlurred` to their silhouette;
text, stickers, and image content remain sharp.

Buffer Ducky intentionally contains only the bundled Psyduck GIF and a speech
bubble showing memory usage as headache level. Both `2x2` and `1x4` layouts remain
supported, with the normal unlock/resize behavior. The old card header, badge,
pet particles, and full-screen easter egg are removed.

`Wallpapers.toggleSelector()` is the shared wallpaper chooser entry point. The
launcher previously sent `hl.dsp.global(...)` (Lua configuration syntax) through
Hyprland's runtime dispatcher, so `/wallpaper` could fail. Plain wallpaper search
also depended on settings indexing, which is disabled for dashboard style.
Search now includes a dedicated picker action and calls the service directly.
The selector targets the focused screen with a first-screen fallback. External
IPC and compositor shortcuts delegate to the same service, including the system
file-dialog preference.

Checks: `tests/desktop_widgets/check.py` checks blur/solid/glass states and Ducky;
`tests/launcher/check.py` checks discovery across settings styles and direct
activation. Existing Omnitrix and battery checks also cover shared code.

## Inline launcher update (2026-11-30)

Launcher wallpaper actions now use Launcher.openWallpapers() to enter the
launcher thumbnail picker. The Wallpaper command uses enterPicker directly and
keeps the launcher open. Legacy launcher mode retains the standalone shell picker.
The standalone selector still uses Wallpapers.toggleSelector() for external
shortcuts/IPC. Cheatsheet has its own modules/ii/cheatsheet implementation with
Keybinds and Typing test only, bound to Super+/.

## Standalone wallpaper fan (2026-12-30)

The desktop wallpaper shortcut opens the fullscreen fan on the focused monitor.
Scroll, use the arrow keys, or click a wedge to rotate wallpapers through the
center. The Preview button or Space reveals the full crop. Enter or Apply uses
the existing wallpaper switch service. Escape exits Preview, then closes the
fan. Browse opens the existing directory and online picker. Lock-screen
selection continues to use that picker directly.

The fan reads the shared wallpaper model in its configured order and filters
locally. It loads only twelve neighboring images at a reduced decode size and
loads the selection at monitor resolution for Preview. The renderer uses
`modules/ii/wallpaperSelector/shaders/wallpaper-slice-v2.frag.qsb`. After editing the shader,
rebuild it with Qt's `qsb --glsl '100 es,120,150' --hlsl 50 --msl 12 -o wallpaper-slice-v2.frag.qsb wallpaper-slice-v2.frag`
from the shader directory.

The fan shader samples each wallpaper in desktop coordinates using the same
centered cover crop as the standard background. Rotation moves the wedge masks
across those fixed crops. The flower counter leads a radial reveal and remains
visible as the fan retracts. The wheel follows fractional trackpad input and
settles onto the nearest wallpaper while keeping velocity across repeated input.

The hidden fan keeps a ring of 20 decoded textures warm for its 12 visible
wedges. It reveals only when all opening wedges are ready. On Apply the
selected wedge expands to cover the monitor, then the background reports when
the full-resolution wallpaper can take over. The picker transition replaces
the regular wallpaper animation only on the monitor that opened the fan.

Settings → Interface → Wallpaper selector now presents Fan and File picker
as explicit choices. Both settings layouts use the existing
`wallpaperSelector.useSystemFileDialog` preference, so Fan is the default and
older saved file-picker preferences still apply. The desktop wallpaper
shortcut and the desktop wallpaper entry in Settings share the same routing.
