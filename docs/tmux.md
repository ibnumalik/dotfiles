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

## Clipboard (OSC 52)

Copy mode uses `~/.tmux/osc52-yank.sh` (and `osc52-yank-nl.sh` to strip newlines) with portable `base64 | tr -d '\n'`, so yanking works over SSH on both macOS and Linux.
