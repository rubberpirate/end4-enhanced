# Dotfiles installer

Run `./install.sh` for an existing illogical-impulse install, or use `./install.sh full` to run the official upstream bootstrap before migrating. The migration installs the standalone end4-enhanced Quickshell runtime and overlays the shipped Hyprland and Fish configuration under `~/.config`. It preserves existing illogical-impulse preferences, monitor layouts, and Hyprland custom overrides. Each migration reports its backup directory under `${XDG_STATE_HOME:-$HOME/.local/state}/end4-enhanced/backups`.

Run `bash tests/install.sh` to check the two modes with a temporary home and a stub upstream bootstrap. The test uses the real Hyprland configuration verifier.
