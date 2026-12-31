#!/bin/bash
# Exercise the real renderers against an isolated home, with no live session.
set -euo pipefail
cd "$(dirname "$0")/.."
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
export HOME=$temp XDG_STATE_HOME="$temp/state" XDG_CONFIG_HOME="$temp/.config"
export PATH="$temp/bin:$PWD/.local/bin:$PATH"
unset HYPRLAND_INSTANCE_SIGNATURE YAVAOS_APPEARANCE YAVAOS_PALETTE_IMAGE
config=$HOME/.config/yavaos
mkdir -p "$config/themes" "$temp/bin"
cp -a .config/yavaos/{themed,appearance,current,shell.json,yavaos-menu.jsonc} "$config/"
cp -a .config/yavaos/themes/{nord,catppuccin} "$config/themes/"
cat >"$temp/bin/hyprctl" <<'STUB'
#!/bin/bash
case $1 in
  -j) echo '[{"name":"eDP-1"},{"name":"HDMI-A-2"}]' ;;
  reload) echo ok ;;
  configerrors) echo "${CONFIG_ERRORS:-}" ;;
esac
STUB
ln -s /bin/true "$temp/bin/yavaos-shell"
chmod +x "$temp/bin/hyprctl"

yavaos-doctor --validate
yavaos-profile monitor mirror
grep -qx HDMI-A-2 "$XDG_STATE_HOME/yavaos/monitor.profile"
yavaos-profile session gaming
if CONFIG_ERRORS=broken yavaos-profile session presentation; then exit 1; fi
[[ $(yavaos-profile session) == gaming ]]

current=$config/current
before=$(cat "$current/theme.name")
touch "$temp/wallpaper.png"
ln -nsf "$temp/wallpaper.png" "$current/background"
cp "$current/theme/colors.toml" "$temp/original"
YAVAOS_APPEARANCE=minimal yavaos-theme-set nord
[[ $(cat "$current/theme/appearance.name") == minimal ]]
ln -nsf "$temp/other.png" "$current/background"
yavaos-theme-rollback
cmp "$temp/original" "$current/theme/colors.toml"
[[ $(cat "$current/theme.name") == "$before" && $(readlink "$current/background") == "$temp/wallpaper.png" ]]
echo 'accent = "invalid"' >"$config/themes/nord/colors.toml"
if yavaos-theme-set nord 2>"$temp/errors"; then exit 1; fi
cmp "$temp/original" "$current/theme/colors.toml"
echo '{"bar":null}' >"$config/shell.json"
if yavaos-doctor --validate >"$temp/errors"; then exit 1; fi
grep -q 'ERROR shell.json' "$temp/errors"

node <<'JS'
const assert = require("node:assert/strict")
const h = require("./.config/yavaos/shell/plugins/clipboard/ClipboardHistory.js")
let history = h.addEntry([], "hello")
history = h.togglePin(history, 0)
history = h.addEntry(history, {type:"image", path:"/tmp/img.png"}, 2)
history = h.togglePin(history, 1)
history = h.parseHistory(JSON.stringify(history))
assert.equal(h.displayRows(history, "hello")[0].index, 1)
assert.ok(h.displayRows(history, "image")[0].previewText.startsWith("★"))
history = h.togglePin(history, 0)
history = h.addEntry(history, "world", 2)
assert.equal(history[0].text, "hello")
assert.equal(history[1].text, "world")
assert.equal(h.addEntry(history, "hello")[0].pinned, true)
JS
echo "Desktop tests passed"
