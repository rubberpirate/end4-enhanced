#!/usr/bin/env bash
set -euo pipefail

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

usage() {
    printf 'Usage: %s [full|update]\n  full    Install illogical-impulse first, then migrate to end4-enhanced.\n  update  Pull the current branch and install the updated dotfiles.\n          With no argument, migrate an existing illogical-impulse installation.\n' "$0"
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    ""|full|update) ;;
    *) usage >&2; exit 2 ;;
esac
(( $# <= 1 )) || { usage >&2; exit 2; }
(( EUID != 0 )) || fail "Run this installer as your desktop user."

installer=$(realpath -e -- "${BASH_SOURCE[0]}")
source_dir=$(dirname -- "$installer")
config_dir=$HOME/.config
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}
shell_dir=$config_dir/quickshell/end4-enhanced
ii_config=$config_dir/illogical-impulse/config.json

[[ -f $source_dir/shell.qml && -d $source_dir/config/hypr ]] ||
    fail "Run install.sh from the end4-enhanced checkout."
[[ ${XDG_CONFIG_HOME:-$config_dir} -ef $config_dir || ${XDG_CONFIG_HOME:-$config_dir} == "$config_dir" ]] ||
    fail "These dotfiles require the default XDG config location ($config_dir)."

if [[ ${1:-} == update ]]; then
    git -C "$source_dir" pull --ff-only || fail "Could not update the end4-enhanced checkout."
    exec "$installer"
fi

if [[ ${1:-} == full ]]; then
    printf 'Installing illogical-impulse…\n'
    bootstrap=$(curl -fsSL https://ii.clsty.link/get) ||
        fail "Could not download the illogical-impulse installer."
    [[ -n $bootstrap ]] || fail "The illogical-impulse installer download was empty."
    bash <(printf '%s\n' "$bootstrap") ||
        fail "The illogical-impulse installer failed."
fi

[[ -f $config_dir/quickshell/ii/shell.qml ]] ||
    fail "Could not find illogical-impulse. Run ./install.sh full first."
for dependency in rsync qs Hyprland; do
    command -v "$dependency" >/dev/null || fail "Missing dependency: $dependency"
done
if [[ ! -e $ii_config && ! -L $ii_config ]]; then
    command -v jq >/dev/null || fail "Missing dependency: jq"
    # Remove paths specific to the machine the example settings came from.
    initial_settings=$(jq -e 'del(.background.wallpaperPath,
        .background.widgets.customImage.path, .screenRecord.savePath, .sidebar.bannerImage)
        | .background.widgets.customImage.enable = false' "$source_dir/config/illogical-impulse/config.json")
fi

backup_root=$state_dir/end4-enhanced/backups
mkdir -p -- "$backup_root"
backup_dir=$(mktemp -d "$backup_root/install.XXXXXXXX")
printf 'Backing up replaced files to %s\n' "$backup_dir"
sync_options=(-a --checksum --delay-updates --backup --no-owner --no-group)

if [[ ! $source_dir -ef $shell_dir ]]; then
    mkdir -p -- "$shell_dir"
    rsync "${sync_options[@]}" --backup-dir="$backup_dir/quickshell/end4-enhanced" \
        --exclude=__pycache__/ --exclude=/scripts/iiLink/ii_link \
        --exclude=/scripts/iiLink/.ii_link.stamp --exclude=/scripts/iiLink/ii_link_src/target/ \
        "$source_dir"/*.qml "${source_dir}/"{assets,defaults,modules,panelFamilies,scripts,services,translations} "$shell_dir/"
    ln -sfnT -- "$installer" "$shell_dir/install.sh"
fi

mkdir -p -- "$config_dir/hypr" "$config_dir/fish" "$config_dir/illogical-impulse"
rsync "${sync_options[@]}" --backup-dir="$backup_dir/hypr" \
    --exclude=/custom/ --exclude=/apps.lua --exclude='/monitors.*' --exclude='/workspaces.*' \
    "$source_dir/config/hypr/" "$config_dir/hypr/"
rsync -a --ignore-existing "$source_dir/config/hypr/custom/" "$config_dir/hypr/custom/"
rsync "${sync_options[@]}" --backup-dir="$backup_dir/fish" \
    --exclude=/fish_variables --exclude='*.bak' "$source_dir/config/fish/" "$config_dir/fish/"
if [[ -v initial_settings && ! -e $ii_config && ! -L $ii_config ]]; then
    (set -o noclobber; printf '%s\n' "$initial_settings" > "$ii_config")
fi

Hyprland --verify-config -c "$config_dir/hypr/hyprland.lua" ||
    fail "Hyprland could not load the installed Lua configuration. Backups: $backup_dir"

if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} && -n ${WAYLAND_DISPLAY:-} ]]; then
    [[ $(hyprctl reload) == ok ]] || fail "Hyprland reload failed. Backups: $backup_dir"
    if qs kill -c ii >/dev/null 2>&1; then
        restart_ii=true
    else
        restart_ii=false
    fi
    if ! qs -d -n -c end4-enhanced; then
        if "$restart_ii"; then qs -d -n -c ii || true; fi
        fail "Could not start end4-enhanced. Backups: $backup_dir"
    fi
else
    printf 'Start Hyprland to launch end4-enhanced.\n'
fi

printf 'Installed end4-enhanced.\n'
