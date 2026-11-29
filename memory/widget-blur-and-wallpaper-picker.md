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
