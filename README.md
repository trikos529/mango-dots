# mango-dots

My [MangoWM](https://github.com/mangowm/mango) (Wayland) setup on Arch Linux —
**Tokyo Night** palette, Raycast-style launcher, Windows-style screenshots and
emoji picker.

![Desktop](assets/desktop.jpg)

| Launcher (Raycast-style rofi) | Emoji picker (`Super+Period`) |
|---|---|
| ![Launcher](assets/launcher.jpg) | ![Emoji](assets/emoji.jpg) |

## What's inside

| Path | What it is |
|---|---|
| `config/mango/` | MangoWM config (keybinds, layout, Tokyo Night theme) |
| `config/waybar/` | The bar (adapted from **Zei**'s rice, see credits) |
| `config/mangobar/` | Alternative bar config for `mangobar-git` |
| `config/rofi/` | Raycast-inspired rofi theme (`themes/raycast.rasi` + variants) |
| `config/kitty/` | Kitty terminal, Tokyo Night |
| `config/dunst/` | Notification daemon styling |
| `config/environment.d/` | `TERMINAL=kitty` |
| `local/bin/mango-screenshot` | Region / full / window / monitor screenshots |
| `local/bin/mango-emoji` | Searchable emoji picker, copies to clipboard |
| `local/bin/mango-wallpaper` | Wallpaper picker / random wallpaper via `swaybg` |
| `share/mango-emoji/emoji.tsv` | Every fully-qualified Unicode emoji + name |
| `sddm/` | WhiteSur-dark-herzane SDDM login theme (vendored) + installer |

## Keybinds

| Keys | Action |
|---|---|
| `Super+Return` / `Super+T` | Terminal (kitty) |
| `Super+R` / `Super+Space` | Launcher (rofi) |
| `Super+E` | File manager (Orbit) |
| `Super+Period` | Emoji picker → clipboard |
| `Super+Shift+S` | Snip a region → clipboard → annotate in `swappy` |
| `Print` | Whole desktop → clipboard |
| `Super+Print` | Focused window → clipboard |
| `Super+Shift+Print` | Focused monitor → clipboard |
| `Super+W` / `Super+Shift+W` | Pick wallpaper / random wallpaper |
| `Super+Q` | Close window |
| `Super+V` | Toggle floating |
| `Super+F` | Toggle fullscreen |
| `Super+1…9` / `Super+Shift+1…9` | View tag / move window to tag |
| `Super+N` | Cycle layout |
| `Super+S` | Scratchpad |
| `Super+M` | Quit MangoWM |

Screenshots land in `~/Pictures/Screenshots/` and are copied to the clipboard
before the editor opens, so `Ctrl+V` works immediately.

## Keyboard layouts

English (US) and Greek (`gr`) are enabled via `xkb_rules_layout=us,gr` in
`config/mango/config.conf`; toggle with **Alt+Shift** (`grp:alt_shift_toggle`).

## Install

```bash
git clone https://github.com/trikos529/mango-dots.git
cd mango-dots
./install.sh            # symlinks into ~/.config, ~/.local/bin, ~/.local/share
```

`install.sh` backs up any existing files to `~/.mango-dots-backup-<date>` first.
Use `./install.sh --copy` if you prefer real copies instead of symlinks.

Then apply:

```bash
mmsg dispatch reload_config     # mango keybinds
pkill -x waybar; waybar &       # restart the bar
```

> **Paths:** the mango config uses absolute paths (`/home/thanasis/...`).
> Adjust them if your username is different:
> `grep -rl /home/thanasis ~/.config/mango | xargs sed -i "s|/home/thanasis|$HOME|g"`

## SDDM login theme

The repo vendors [WhiteSur-dark-herzane](https://github.com/herzane52/WhiteSur-dark-herzane)
(v1.0.2, GPL-3.0) in `sddm/WhiteSur-dark-herzane/`. It needs the KDE Plasma 6 QML
modules from `plasma-workspace` and `plasma5support`; the installer adds them with
pacman if they're missing.

```bash
sudo ./sddm/install.sh
```

This installs the theme to `/usr/share/sddm/themes/WhiteSur-dark-herzane` and
selects it via `/etc/sddm.conf.d/zz-WhiteSur-dark-herzane.conf`. It also sets
`InputMethod=` in `/etc/sddm.conf` so SDDM does not pop up the on-screen virtual
keyboard by default. The theme's UI strings are in English (the upstream theme
had hardcoded Turkish strings). It takes effect at the next SDDM login screen.
Uninstall with `sudo ./sddm/install.sh --uninstall`.

## Dependencies

```bash
sudo pacman -S --needed mangowm waybar rofi kitty dunst \
    grim slurp swappy wl-clipboard jq swaybg \
    noto-fonts-emoji ttf-jetbrains-mono-nerd
```

Optional: `mangobar-git` (AUR) if you want to use `config/mangobar` instead of waybar.

The `Super+E` binding launches Orbit at `~/.local/bin/orbit`; install Orbit
separately (its installer also registers it as the default folder handler).

The rofi theme targets **rofi 2.x** (`@theme` syntax). Tested with rofi 2.1.2.
Emoji render in colour through Noto Color Emoji + JetBrainsMono Nerd Font.

## Credits

- **Bar:** adapted from [Zeibytes/most-racist-rice-V2](https://github.com/Zeibytes/most-racist-rice-V2) — thanks, zei. 🙏
- **MangoWM:** [DreamMaoMao / mangowm](https://github.com/mangowm/mango)
- **Tokyo Night** palette: [enkia/tokyo-night-vscode-theme](https://github.com/enkia/tokyo-night-vscode-theme)
- **Raycast-inspired rofi theme:** written for this repo on top of rofi's rasi format
- **Screenshots/emoji:** built on `grim`, `slurp`, `swappy`, `wl-clipboard` and
  the Unicode [emoji-test.txt](https://unicode.org/Public/emoji/latest/emoji-test.txt) data
- **SDDM theme:** [herzane52/WhiteSur-dark-herzane](https://github.com/herzane52/WhiteSur-dark-herzane),
  split from [WhiteSur-kde](https://github.com/vinceliuice/WhiteSur-kde) (GPL-3.0)
- Inspired by Raycast, Windows Snip & Sketch and the Win+Period emoji panel

## License

MIT — see [LICENSE](LICENSE).
