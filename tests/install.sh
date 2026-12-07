#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
unset XDG_CONFIG_HOME XDG_STATE_HOME HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY
export HOME=$fixture/home XDG_RUNTIME_DIR=$fixture/runtime
export PATH=$fixture/bin:$PATH
mkdir -p "$HOME" "$XDG_RUNTIME_DIR" "$fixture/bin"

# Simulate the upstream download. Hyprland validates the actual installed Lua files.
cat > "$fixture/bin/curl" <<'EOF'
#!/usr/bin/env bash
set -eu
[[ $* == '-fsSL https://ii.clsty.link/get' ]]
if [[ -v FAIL_BOOTSTRAP ]]; then
    printf 'exit 42\n'
else
    cat <<'BOOTSTRAP'
set -eu
test ! -e "$HOME/.config/quickshell/end4-enhanced"
mkdir -p "$HOME/.config/quickshell/ii"
printf 'upstream\n' > "$HOME/.config/quickshell/ii/shell.qml"
BOOTSTRAP
fi
EOF
chmod +x "$fixture/bin/curl"

if "$repo/install.sh"; then
    echo "Migration accepted a missing upstream installation." >&2
    exit 1
fi
if FAIL_BOOTSTRAP=1 "$repo/install.sh" full; then
    echo "Full installation accepted a failed upstream installer." >&2
    exit 1
fi
test ! -e "$HOME/.config/quickshell/end4-enhanced"

cd "$fixture"
"$repo/install.sh" full
config=$HOME/.config
cmp "$repo/shell.qml" "$config/quickshell/end4-enhanced/shell.qml"
grep -Fx 'upstream' "$config/quickshell/ii/shell.qml"
grep -Fx 'hl.env("qsConfig", "end4-enhanced")' "$config/hypr/hyprland/variables.lua"
jq -e '.background.wallpaperPath == null' "$config/illogical-impulse/config.json"

printf '{"local": true}\n' > "$config/illogical-impulse/config.json"
printf 'local\n' > "$config/fish/config.fish"
printf -- '-- local\n' > "$config/hypr/custom/env.lua"
"$repo/install.sh"
grep -Fx '{"local": true}' "$config/illogical-impulse/config.json"
grep -Fx -- '-- local' "$config/hypr/custom/env.lua"
grep -Fx 'local' "$HOME/.local/state/end4-enhanced/backups"/install.*/fish/config.fish
cmp "$repo/config/fish/config.fish" "$config/fish/config.fish"
