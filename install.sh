#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASHRC_MARKER='# personal additions (dotfiles)'
BASHRC_BLOCK='# personal additions (dotfiles)
[ -f ~/.local/bin/bashmarks.sh ] && . ~/.local/bin/bashmarks.sh
# Let bashmarks `g` (go) and `d` (delete) win over Omarchy'"'"'s git/docker aliases
unalias g d 2>/dev/null
[ -f ~/.config/bash/aliases.sh ] && . ~/.config/bash/aliases.sh'

if ! command -v stow >/dev/null 2>&1; then
    echo "[install] stow not found, installing via pacman"
    sudo pacman -S --needed --noconfirm stow
fi

cd "$DOTFILES_DIR"
echo "[install] stowing packages into $HOME"

# SSH needs strict perms before stow links to it, and a sockets dir for ControlMaster.
chmod 700 "$DOTFILES_DIR/ssh/.ssh"
chmod 600 "$DOTFILES_DIR/ssh/.ssh/config"
mkdir -p "$HOME/.ssh/sockets"
chmod 700 "$HOME/.ssh" "$HOME/.ssh/sockets"

# chromium-flags.conf is gitignored (it holds OAuth secrets). Seed it from the
# tracked template on first install; never overwrite a user-edited copy.
CHROMIUM_FLAGS="$DOTFILES_DIR/chromium/.config/chromium-flags.conf"
if [[ ! -f "$CHROMIUM_FLAGS" ]]; then
    cp "$CHROMIUM_FLAGS.example" "$CHROMIUM_FLAGS"
fi

# Omarchy ships real files where these packages link, and stow refuses to
# replace them. Move them aside once; symlinks from an earlier run are kept.
for file in bindings input monitors; do
    target="$HOME/.config/hypr/$file.lua"
    if [[ -f "$target" && ! -L "$target" ]]; then
        mv "$target" "$target.bak.$(date +%s)"
    fi
done

stow --target="$HOME" --restow applications git bashmarks bash chromium hypr omarchy starship ssh

if ! grep -qF "$BASHRC_MARKER" "$HOME/.bashrc"; then
    echo "[install] adding personal-additions block to ~/.bashrc"
    printf '\n%s\n' "$BASHRC_BLOCK" >> "$HOME/.bashrc"
fi

# ~/.config/hypr/hyprland.lua is Omarchy's own file, not a stow package, and it
# only loads a fixed list of personal modules. Append ours idempotently so it
# survives a fresh install or `omarchy refresh hyprland`.
HYPRLAND_LUA="$HOME/.config/hypr/hyprland.lua"
WINDOWS_LINE='require("hypr.windows")'
if [[ -f "$HYPRLAND_LUA" ]] && ! grep -qxF "$WINDOWS_LINE" "$HYPRLAND_LUA"; then
    echo "[install] loading windows.lua from hyprland.lua"
    printf '\n%s\n' "$WINDOWS_LINE" >> "$HYPRLAND_LUA"
fi

# Screensaver after 10 minutes, lock after 20 (seconds since idle began). The
# Omarchy shell rewrites shell.json itself, so set the keys rather than stow it.
SHELL_JSON="$HOME/.config/omarchy/shell.json"
if [[ -f "$SHELL_JSON" ]]; then
    if updated="$(jq '.idle.screensaver = 600 | .idle.lock = 1200' "$SHELL_JSON")"; then
        printf '%s\n' "$updated" > "$SHELL_JSON"
    fi
fi

# Disable pinch-to-zoom in both browsers: the touchpad triggers it on scroll.
# Each reads its own flags file, and Omarchy edits both, so append if missing.
# The leading newline guards against a last line without one.
for flags in chromium-flags.conf chrome-flags.conf; do
    if ! grep -qxF -- '--disable-pinch' "$HOME/.config/$flags" 2>/dev/null; then
        echo "[install] disabling pinch-to-zoom in $flags"
        printf '\n%s\n' '--disable-pinch' >> "$HOME/.config/$flags"
    fi
done

# Symlink vendored wallpapers into each Omarchy theme's user-backgrounds folder
# (named after the theme's directory, e.g. tokyo-night).
WALLPAPER_SRC="$DOTFILES_DIR/wallpapers/legacy-mountains.png"
if [[ -f "$WALLPAPER_SRC" ]]; then
    echo "[install] installing wallpapers into Omarchy theme background folders"
    shopt -s nullglob
    for theme_dir in /usr/share/omarchy/themes/*/ "$HOME/.config/omarchy/themes"/*/; do
        target_dir="$HOME/.config/omarchy/backgrounds/$(basename "$theme_dir")"
        mkdir -p "$target_dir"
        ln -nsf "$WALLPAPER_SRC" "$target_dir/$(basename "$WALLPAPER_SRC")"
    done
    shopt -u nullglob
fi

echo "[install] done. open a new shell or 'source ~/.bashrc' to use bashmarks (s, g, p, d, l)."
