#!/usr/bin/env bash
# mango-dots installer — symlinks (or copies) this repo into your home.
#
# Usage:
#   ./install.sh           # symlink files (default, easy to update with git pull)
#   ./install.sh --copy    # copy files instead of symlinking
#
# Existing files are backed up to ~/.mango-dots-backup-<date> first.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="link"

for arg in "$@"; do
    case "$arg" in
        --copy) MODE="copy" ;;
        -h|--help)
            sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 2
            ;;
    esac
done

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.mango-dots-backup-$STAMP"

msg()  { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }

place() { # $1 = source file, $2 = destination path
    local src="$1" dst="$2"

    mkdir -p "$(dirname "$dst")"

    if [ -L "$dst" ]; then
        rm -f "$dst"
    elif [ -e "$dst" ]; then
        local rel="${dst#"$HOME"/}"
        mkdir -p "$BACKUP/$(dirname "$rel")"
        mv "$dst" "$BACKUP/$rel"
    fi

    if [ "$MODE" = "copy" ]; then
        cp "$src" "$dst"
    else
        ln -s "$src" "$dst"
    fi
}

install_tree() { # $1 = repo subdir, $2 = destination root
    local base="$1" target="$2" src rel
    [ -d "$ROOT/$base" ] || return 0

    while IFS= read -r -d '' src; do
        rel="${src#"$ROOT/$base/"}"
        place "$src" "$target/$rel"
    done < <(find "$ROOT/$base" -type f -print0)
}

msg "Installing mango-dots ($MODE mode)"

install_tree config     "$HOME/.config"
install_tree local/bin  "$HOME/.local/bin"
install_tree share      "$HOME/.local/share"

chmod +x "$HOME/.local/bin/mango-screenshot" \
         "$HOME/.local/bin/mango-wallpaper" \
         "$HOME/.local/bin/mango-emoji" 2>/dev/null || true

if [ -d "$BACKUP" ]; then
    warn "Old files backed up to $BACKUP"
fi

msg "Done. Apply the changes with:"
echo "    mmsg dispatch reload_config      # mango keybinds"
echo "    pkill -x waybar; waybar &        # restart the bar"
echo
echo "Optional SDDM login theme (needs root):"
echo "    sudo ./sddm/install.sh"
echo
echo "If your username is not 'thanasis', fix the absolute paths in"
echo "config/mango/config.conf, e.g.:"
echo "    grep -rl /home/thanasis ~/.config/mango | xargs sed -i \"s|/home/thanasis|\$HOME|g\""
