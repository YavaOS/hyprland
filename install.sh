#!/bin/bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
case ${1:-} in
  --check) exec "$repo/.local/bin/yavaos-doctor" --deps ;;
  --install-deps) exec "$repo/.local/bin/yavaos-doctor" --deps --install ;;
  "") ;;
  *) echo "Usage: ./install.sh [--check|--install-deps]" >&2; exit 2 ;;
esac

link() {
  local source=$1 target=$2
  if [[ -e $target || -L $target ]]; then
    [[ $target -ef $source ]] || echo "Keeping existing $target" >&2
  else
    ln -sT -- "$source" "$target"
  fi
}
mkdir -p "$HOME/.config" "$HOME/.local/bin"
for name in alacritty kitty autostart bash yavaos btop chromium chromium-flags.conf brave-flags.conf elephant walker fcitx5 fontconfig hypr uwsm; do
  link "$repo/.config/$name" "$HOME/.config/$name"
done
for script in "$repo"/.local/bin/yavaos-*; do
  link "$script" "$HOME/.local/bin/${script##*/}"
done
