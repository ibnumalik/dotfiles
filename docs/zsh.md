# Zsh

`~/.zshrc` is a thin entrypoint that loads configs from `~/.config/zsh/` in order:

- `common.zsh` — shared settings, completion cache, aliases, helper functions, `mise`, and `zoxide`
- `darwin.zsh` — macOS-specific config (`starship`, Homebrew `fzf`, Antigravity paths)
- `linux.zsh` — Linux-specific loader that sources modules in `~/.config/zsh/linux.d/`
- `local.zsh` — machine-only overrides and secrets (untracked, `chmod 600`)

## `linux.d/` modules

- `10-env.zsh` — `PATH` additions (Go, Rust, Bun, pnpm, dotnet, opencode), `PAGER`/`EDITOR`, `vi` symlink guard
- `20-prompt.zsh` — `powerline-go` prompt setup
- `30-tools.zsh` — `fzf`, `broot`, `bun` completions, `tabtab`
- `40-aliases.zsh` — `trash-cli` `rm` wrapper (`undelete`, `rmbin`, `rmpurge`), `db`, `update_mirrorlist`

## Archived

- `~/.config/zsh/archive/kp.zsh` — old KeePassXC helper superseded by `keepassxc-tui` (configurable via `KP_DB_PATH`, not auto-loaded)

## Design notes

- Tool initializers (`zoxide`, `mise`, `starship`, `fzf`) are guarded with `(( $+commands[...] ))` so fresh machines don't print errors on startup.
- Runtime version management is standardized on [`mise`](https://mise.jdx.dev/) across macOS and Linux.
