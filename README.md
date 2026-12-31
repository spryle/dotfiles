# dotfiles

Personal dotfiles for [Omarchy](https://omarchy.org/) 4 (Arch Linux + Hyprland), managed with [GNU Stow](https://www.gnu.org/software/stow/) and a small idempotent `install.sh`.

## Quick start

```bash
git clone <repo> ~/Projects/dotfiles
cd ~/Projects/dotfiles
# First-time on a new machine? Walk through hosts/<your-machine>.md first.
./install.sh
```

`install.sh` is idempotent — re-run any time, after pulling new commits, or after `omarchy update`.

## What's in it

| Package | Lands at | Purpose |
|---|---|---|
| `applications/` | `~/.local/share/applications/` | Extra desktop entries for the app launcher — `battlenet.desktop` launches Lutris's Battle.net install directly (`lutris:rungame/battlenet`) |
| `git/` | `~/.config/git/{config,ignore}` | Identity + aliases, merged with Omarchy's defaults (XDG path, no `~/.gitconfig`) |
| `bashmarks/` | `~/.local/bin/bashmarks.sh` | Directory bookmarks — `s name`, `g name`, `p name`, `d name`, `l` |
| `bash/` | `~/.config/bash/aliases.sh` | Personal shell aliases (`p='pnpm'`, …) |
| `chromium/` | `~/.config/chromium-flags.conf` | Omarchy's Wayland defaults + `--disable-pinch` (seeded from `.example`, gitignored — holds local OAuth secrets) |
| `hypr/` | `~/.config/hypr/{input,monitors,bindings,windows}.lua` | Touchpad + GB keyboard, 3x HiDPI scale, app shortcuts, window rules (WoW fullscreen). Loaded after Omarchy's defaults, so only overrides live here. `windows.lua` isn't in Omarchy's load list, so `install.sh` appends it |
| `omarchy/` | `~/.config/omarchy/branding/screensaver.txt` | Custom ASCII-art screensaver banner |
| `starship/` | `~/.config/starship.toml` | Catppuccin Powerline preset |
| `ssh/` | `~/.ssh/config` | 1Password SSH agent + ControlMaster multiplexing + named hosts |
| `wallpapers/` | symlinked into every Omarchy theme | Personal wallpaper, joins the cycle for whichever theme is active |

## How it works

Each top-level folder (except `wallpapers/`, `hosts/`, `system/`, and `notes/`) is a stow package whose internal layout mirrors `$HOME`. So `git/.config/git/config` lands at `~/.config/git/config` as a symlink back into the repo — edit either place, you're editing the same file.

`install.sh` handles the bits stow alone can't:

- installs stow via pacman if missing
- sets perms on SSH files (`600` on `config`, `700` on `~/.ssh` and `~/.ssh/sockets/`) — git doesn't track those mode bits
- appends a personal-additions block to Omarchy's `~/.bashrc` (sourcing bashmarks + aliases, plus `unalias g d` so bashmarks wins over Omarchy's `git`/`docker` aliases)
- moves Omarchy's stock `hypr/*.lua` files aside so stow can link ours
- sets the screensaver and lock timeouts in Omarchy's `shell.json`
- makes sure `--disable-pinch` is in both `chromium-flags.conf` and `chrome-flags.conf` (each browser reads only its own)
- fans the wallpaper out into every Omarchy theme's user-backgrounds folder

## Adding a new config

1. Create `pkg-name/` in the repo, mirroring the target path: e.g. `pkg-name/.config/<app>/<file>`.
2. Add `pkg-name` to the `stow --restow` line in `install.sh`.
3. If the target already exists on disk (Omarchy ships defaults for most things), delete it before stowing — stow refuses to clobber real files.
4. Re-run `./install.sh` and commit.

When forking an Omarchy default, copy the current template (from `/usr/share/omarchy/config/<app>/`) into your stow package first, then layer your changes on top.

## System config (needs root)

`system/` mirrors `/etc` and holds non-host-specific config that must live outside `$HOME`. The top-level `install.sh` doesn't touch `/etc` — apply these with the dedicated installer, which copies each tracked file to its mirrored `/etc` path and restarts any affected services:

```bash
./system/install.sh   # asks for sudo password once
```

Idempotent — re-run after pulling new commits. Currently installs:

- `etc/systemd/resolved.conf.d/dns.conf` — route DNS through Cloudflare + Quad9 (via `Domains=~.` so it overrides DHCP-pushed resolvers on every link), bypassing ISP-level DNS filtering. See the file header for the rationale.
- `etc/keyd/tartarus.conf` — remaps the Razer Tartarus Pro keypad, without any Razer software. Digits `1`-`0` across the top two rows, `NUMPAD1`-`NUMPAD9` below (distinct from the digits and unbound by default in most games, so everything can be bound in-game without clashes), `Tab` on the round thumb button. Scoped to the keypad's USB id (`1532:0244`), so the Blade's own keyboard (`1532:0252`) is untouched. Installs `keyd` via pacman if missing, validates the config, then enables the service. See the file header for the full before/after layout.
- `etc/sysctl.d/99-swappiness.conf` — drop `vm.swappiness` from the default 60 to 10, so the kernel reclaims page cache before evicting application memory. System-wide, not per-process. See the file header for the rationale.

## Per-host notes

Anything host-specific that can't live in `$HOME` (kernel command line, BIOS, hardware quirks, third-party GUI toggles) goes in `hosts/<machine>.md` as a checklist, with any tracked system files under `hosts/<machine>/etc/...`. Walk through the relevant file before running `install.sh` on a fresh box.

## App setup notes

`notes/` collects per-application setup gotchas that apply across hosts and aren't config files — first-run procedures, why certain choices were made, workarounds for known bugs. Skim the relevant file when installing the app on a fresh machine.

- [`notes/expressvpn.md`](notes/expressvpn.md) — CLI-only setup (Qt GUI unusable on HiDPI), activation via temp file, background-mode flag.
