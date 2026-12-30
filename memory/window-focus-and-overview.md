# Window focus and overview previews

Hyprland loads `hyprland/shellOverrides/main.lua` after its base settings. In end4-enhanced's **Settings → Hyprland → Mouse → Follow mouse**, **Full** writes `input.follow_mouse = 1` for focus on hover. **Explicit** writes `3`, which separates pointer input from keyboard focus even on click.

Both workspace overview styles share `modules/ii/overview/OverviewWindow.qml`. Its live capture source is cleared when the overview closes or an ancestor hides the preview, such as when a search query is entered. Clearing the query restores live capture.
