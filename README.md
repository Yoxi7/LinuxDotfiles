# dotfiles

Personal dotfiles for an Arch Linux Wayland desktop based on **MangoWM** and **Quickshell**, managed with **GNU Stow**.

## Stack

- [MangoWM](https://github.com/mangowm/mango) — Wayland compositor
- [Quickshell](https://git.outfoxxed.me/outfoxxed/quickshell) — Desktop shell

## Structure

```text
retro-dotfiles/
├── mango/          # MangoWM configuration
├── quickshell/     # Quickshell configuration
├── alacritty/      # Terminal
├── gtk/            # GTK themes
├── rofi/           # Screen sharing source picker
├── zsh/            # Shell configuration
├── starship/       # Prompt
├── bin/            # Custom utilities
└── install.sh      # Installation script
```

## Installation

```bash
git clone <repository-url> ~/retro-dotfiles
cd ~/retro-dotfiles
chmod +x install.sh
./install.sh
```

Alternatively, install dependencies and MangoWM/Quickshell manually, then deploy configurations using Stow:

```bash
stow -v -R -t "$HOME" mango quickshell alacritty bin zsh starship gtk rofi
```

## Themes

Open the Material theme selector with `Super + ,` → **Тема**. It provides seven presets and individual color overrides with live previews. The palette is synchronized across Quickshell, MangoWM, Alacritty, GTK 3/4, Starship and the Rofi screen-sharing picker.

The same controls are available from the terminal:

```bash
qs-theme list
qs-theme preset graphite
qs-theme color primary "#d0bcff"
qs-theme reset-color primary
qs-theme reset
qs ipc call theme state
```

Use `dynamic-dark` or `dynamic-light` to derive the palette from the wallpaper. The existing `wallpick` selector and `wall-accent <image>` command update the wallpaper and dynamic palette together.

## Updating

```bash
cd ~/retro-dotfiles
git pull
```

Reload MangoWM with `Super + R` or `mmsg reload`.

## Keybindings

Interactive keybinding reference: `Super + /` or `Super + F1`.

## Launch

Start MangoWM from a TTY:

```bash
mango
```
