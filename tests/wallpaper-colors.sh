#!/bin/bash
# Run from the checkout with Python Pillow installed. No live desktop needed.
set -eu
export HOME=$(mktemp -d)
trap 'rm -rf "$HOME"' EXIT
export PATH="$HOME:$PWD/.local/bin:$PATH"
mkdir -p "$HOME/.config/yavaos/themes"
cp -r .config/yavaos/{appearance,themed} "$HOME/.config/yavaos/"
cp -r .config/yavaos/themes/yava-midnight "$HOME/.config/yavaos/themes/"
for cmd in yavaos-shell hyprctl notify-send; do ln -s /bin/true "$HOME/$cmd"; done
img="$HOME/test photo.jpg"
cp .config/yavaos/themes/yava-midnight/backgrounds/*jpg "$img"
yavaos-wallpapers --dynamic "$img"
curr="$HOME/.config/yavaos/current"
test "$(readlink "$curr/background")" = "$img"
! cmp -s .config/yavaos/themes/yava-midnight/colors.toml "$curr/theme/colors.toml" || exit 1
cp "$curr/theme/colors.toml" "$HOME/first"
yavaos-appearance material
cmp "$HOME/first" "$curr/theme/colors.toml"
if yavaos-wallpapers --dynamic "$HOME/first" 2>/dev/null; then exit 1; fi
cmp "$HOME/first" "$curr/theme/colors.toml"
yavaos-theme-set yava-midnight
cmp .config/yavaos/themes/yava-midnight/colors.toml "$curr/theme/colors.toml"
echo PASS
