# Quickshell startup

Hyprland starts the installed shell with `qs -c end4-enhanced` from `config/hypr/hyprland/execs.lua`. Quickshell needs the session's Wayland socket to create its bar and wallpaper surfaces.

The Illogical Impulse family loads the lock screen, the selected bar, and the wallpaper during startup. The lock screen checks both config and persistent state on completion as well as on readiness changes, so an unlocked session can show the desktop without waiting for the three-second fallback. The wallpaper image decodes asynchronously, desktop widgets load through an asynchronous Loader, and the family starts loading `SecondaryPanels.qml` 250 ms after the startup lock gate clears.

Check the live reload with `qs log -c end4-enhanced --log-times` and use Hyprland's layer list to confirm the bar and background. For startup timing, compare the first non-null Wayland buffer attached to each layer against Quickshell launch in a nested session.
