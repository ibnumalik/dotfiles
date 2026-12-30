# Git

Shared git configuration lives in `~/.gitconfig`.

## Machine-local overrides

`~/.gitconfig` includes `~/.gitconfig.local` (untracked by `yadm`, `chmod 600`). Copy the tracked template to get started on a new machine:

```bash
cp ~/.gitconfig.local.example ~/.gitconfig.local
chmod 600 ~/.gitconfig.local
```

Keep machine-specific values there:
- `[user]` (`name`, `email`) and personal author-filtered aliases (`recap`, `today`, `this-week`, `report`, `mylog`)
- Optional `[diff] external = difft` (only if `difftastic` is installed)
- Host-specific credential helpers

## Templates

- Commit template: `~/Scripts/.git-commit-template`
- Mailmap: `~/Scripts/.mailmap`

## SSH config

`~/.ssh/config` is intentionally kept untracked (mostly personal `Host` entries/IPs with only two shared `Host *` lines).
