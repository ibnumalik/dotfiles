# ibnumalik's dotfiles

Cross-platform configuration for CLI tools and desktop environments (macOS + Linux), managed with [`yadm`](https://yadm.io/).

## Quick start

```bash
yadm clone git@github.com:ibnumalik/dotfiles.git
yadm bootstrap
```

`yadm bootstrap` runs `yadm alt`, enforces `chmod 600` on local secret files (`~/.config/zsh/local.zsh` and `~/.gitconfig.local`), verifies `~/.zshrc`, and prints optional follow-up steps.

## Conventions

- **OS alternates (`##os.*`):** Platform-specific files stay on `master` with `##os.Linux` suffixes so macOS skips them when `yadm alt` runs.
- **Machine-local files (`local.*`):** Private or host-specific settings stay untracked with `chmod 600`:
  - `~/.config/zsh/local.zsh`
  - `~/.gitconfig.local` (copy from `~/.gitconfig.local.example`)
- **Secrets policy:** Never commit tokens, credentials, API keys, `.env`, `.ssh/`, `.aws/`, `.gnupg/`, or `.config/gh/hosts.yml`.

## Tool documentation

- [Zsh](docs/zsh.md) — split shell layout, `linux.d/` modules, `mise`, archived `kp()`
- [tmux](docs/tmux.md) — TPM setup, plugins, keybindings, OSC 52 clipboard
- [Vim](docs/vim.md) — `vim-plug`, `:PlugInstall`, `emmet-vim`
- [Git](docs/git.md) — `~/.gitconfig.local`, templates, SSH decision
- [Desktop & Misc](docs/desktop.md) — fonts, `bat`, `##os.*` alternates, rofi, keyboard
