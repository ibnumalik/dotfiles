# Desktop & Misc

## Fonts

- SauceCodePro Nerd Font
- JetBrains Mono
- Fira Code

## bat

Configured in `~/.config/bat/config` with separate dark (`Nord`) and light (`GitHub`) themes.

## OS alternates (`##os.*`)

Platform-specific files live on `master` using `yadm` alternate suffixes (e.g. `.Xresources##os.Linux`, `qterminal.ini##os.Linux`, `Default (Linux).sublime-keymap##os.Linux`).

Running `yadm alt` creates symlinks for matching files on Linux and leaves macOS clean.

## rofi (Linux)

Wayland doesn't support `rofi` natively; kept as a Linux-only alternate (`.config/rofi/config.rasi##os.Linux`). On X11:

```bash
rofi -show window
```

## Keyboard

Swap `Ctrl` and `Caps Lock`:

- X11: `setxkbmap -option ctrl:swapcaps`
- GNOME: GNOME Tweaks → Keyboard & Mouse → Additional Layout Options → Ctrl position → Swap Ctrl and Caps Lock
