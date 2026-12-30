# tmux

Consistent CLI multiplexer experience across macOS and Linux.

## Plugin manager (TPM)

1. Clone TPM:
   ```bash
   git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
   ```
2. Reload config: `prefix` then `:source ~/.tmux.conf`
3. Install plugins: `prefix` + `I` (capital i)

## Plugins

- `arcticicestudio/nord-tmux`
- `tmux-plugins/tmux-resurrect`
- `tmux-plugins/tmux-continuum` (auto-saves every 15 min, auto-restores on server start)
- `tmux-plugins/tmux-yank`
- `tmux-plugins/tmux-prefix-highlight`
- `tmux-plugins/tmux-battery`

## Keybindings

Default prefix is remapped from `Ctrl+b` to **`Ctrl+a`**.

| Action | Keys |
|---|---|
| Split horizontally | `prefix` `\|` |
| Split vertically | `prefix` `-` |
| Navigate panes | `Alt/Option` + Arrow keys |
| Resize panes (repeatable) | `prefix` `H` / `J` / `K` / `L` |
| Zoom pane toggle | `Alt/Option` + `z` |
| Swap pane | `prefix` `o` / `O` |
| Previous / next window | `prefix` `Ctrl+p` / `Ctrl+n` (also `p` / `n`) |
| Swap window left / right | `Ctrl+Shift+Left` / `Right` |
| Join / send pane | `prefix` `j` / `s` |
| New / last session | `prefix` `S` / `Ctrl+s` |
| Reload config | `prefix` `r` |
| Edit config in split | `prefix` `M` |
| Copy mode (vi keys) | `prefix` `[` then `v` (select), `r` (rectangle), `y` (yank) |

## Clipboard & Copy Mode

Copy mode uses vi keybindings (`mode-keys vi`). Clipboard yanking adapts automatically via `tmux-yank`:

- **macOS (local)**: uses native `pbcopy`
- **Linux desktop (local)**: uses `wl-copy` / `xsel` / `xclip`
- **SSH session or headless Linux**: uses `~/.tmux/osc52-yank.sh` (OSC 52, works over SSH to iTerm2, Terminal.app, Kitty, etc.)

## Local Overrides

Machine- or work-specific tmux settings (such as extra `@resurrect-processes` or plugins) go in `~/.tmux.conf.local` (untracked by yadm, sourced automatically before TPM runs).
