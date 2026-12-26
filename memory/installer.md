# Dotfiles installer

Run `./install.sh` for an existing illogical-impulse install, or use `./install.sh full` to run the official upstream bootstrap before migrating. The migration installs the standalone end4-enhanced Quickshell runtime and overlays the shipped Hyprland and Fish configuration under `~/.config`. It preserves existing illogical-impulse preferences, monitor layouts, and Hyprland custom overrides. Each migration reports its backup directory under `${XDG_STATE_HOME:-$HOME/.local/state}/end4-enhanced/backups`.

Settings → About → Update Dots and the dashboard button both open Kitty and call `install.sh update`. The installed shell links to the installer in the original checkout. Update mode pulls the current branch with `git pull --ff-only` and runs the refreshed installer.

Run `bash tests/install.sh` in a temporary home to check installation and the update entry point. The test stubs the upstream bootstrap and Git pull and uses the real Hyprland configuration verifier.
