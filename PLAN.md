# Dotfiles Restructure - Shared Plan

> Coordination document for **all** agents and humans touching this repo.
> Read this **before** your first commit. Update it **as part of** your commit.

Last updated: 2026-12-29 23:09 (+0800)
Repo: `ibnumalik/dotfiles` (managed by `yadm`, worktree = `$HOME`, repo = `~/.local/share/yadm/repo.git`)

---

## 0. Write lock

```
WRITE LOCK: antigravity (P4)
```

Structural phases (P2, P4) require the lock. Content phases (P3) may run concurrently
*only* on paths you own in the ownership map (section 4).

Rules:

- Before starting a locked phase: write your name in the lock field, commit that line alone.
- When finished: clear the field, commit that line alone.
- If the lock names someone else, **do not edit tracked paths**. Read, propose, wait.
- Never edit the lock line and a config file in the same commit.

Why: every conflict we have had so far came from two writers choosing differently on the
same path within minutes of each other (`Xft.dpi` added 21:31, reverted 21:40). A lock line
costs one commit and removes the entire class of problem.

---

## 1. Ground truth (audited 2026-12-29)

| Fact | Value |
|---|---|
| yadm | 3.5.0, `yadm.managed = true`, `worktree = /home/ibnumalik` |
| remote | `git@github.com:ibnumalik/dotfiles.git` (switched from HTTPS) |
| branch | `master` (plus stale `origin/macos` on the remote) |
| tracked files | 37 |
| OS | EndeavourOS / Arch, `ID=endeavouros`, default shell `/usr/bin/zsh` |
| terminals installed | `wezterm`, `qterminal`, `xterm` (**alacritty not installed**) |
| second clone | `~/dev/github.com/ibnumalik/dotfiles` - archived + deleted |
| secrets in history | none found (see secrets policy, section 6) |

Status of drift at audit time:

- `alacritty.yml` tracked but YAML unsupported since Alacritty 0.13 (P1 fixed)
- `zellij/config.yaml` tracked but YAML unread by Zellij 0.46 (P1 fixed)
- 9 Linux-only files tracked as if universal (P2)
- 12 safe configs untracked (P3)
- `status.showUntrackedFiles = no` hides new configs (P4)

---

## 2. Protocol - rules both agents follow

1. **Re-read this file at the start of every work session.** It is the source of truth.
2. **Check state before and after every step:**
   ```
   yadm fetch origin -q && yadm log --oneline -5 && yadm status --short
   ```
   If a commit appears that is not yours, stop and re-read this file.
3. **Atomic commits, one idea each.** Message style: `area: lowercase summary`
   (matches existing history: `zshrc: fix compinit cache`, `tmux: add OSC 52 yank scripts`).
4. **Never force-push. Never rebase or amend pushed commits.** History is the only undo
   mechanism a dotfiles repo has.
5. **Never `git rm` a file that is not tracked-by-history-recoverable.** It is recoverable
   iff it was tracked before deletion (`yadm show HEAD~1:path`). Untracked files must be
   archived to `~/Backups/` and integrity-tested first.
6. **Validate before committing.** A config that does not parse is worse than no config:
   the app silently falls back to defaults and you never notice.
   - TOML: `python3 -c "import tomllib;tomllib.load(open(p,'rb'))"`
   - shell: `bash -n f` / `zsh -n f`
   - JSON: `python3 -m json.tool f >/dev/null`
7. **Delete deprecated formats, do not coexist.** A repo holding `x.yml` + `x.toml` makes
   the stale one look authoritative on a fresh machine.
8. **Update the phase checkboxes and the "log" section in the same commit** as the work.
9. **No secrets, ever** (section 6). Machine-local values go in the designated local files.

---

## 3. Phases

Legend: `[x]` done, `[~]` in progress, `[ ]` todo

### P0 - Safety net `[x]` (done 2026-12-29 21:31)

- [x] Verified stale clone `~/dev/github.com/ibnumalik/dotfiles` had no unique commits,
      stashes, tags or branches
- [x] Archived it: `~/Backups/dotfiles-legacy-clone-2026-12-29.tar.gz` (119K, `gzip -t` OK)
- [x] Deleted it, with `rm -rf` gated on the archive passing integrity test
- [x] Committed working tree as 2 atomic commits
- [x] Switched remote `https://` -> `git@` and pushed

**Why:** two clones of one remote means two worktrees and guaranteed divergence later.
HTTPS push failed because `credential.helper = cache` is memory-only - a token in
`.git-credentials` would have "fixed" it by putting a long-lived secret on disk, which is
exactly what a synced dotfiles repo must not contain. SSH keys were already present.

### P1 - Kill deprecated-format drift `[x]` (done 2026-12-29 21:39)

- [x] `alacritty.yml` (1500B, 2022) removed; `alacritty.toml` (1401B, 2024) tracked
- [x] `zellij/config.yaml` (23K) removed; `zellij/config.kdl` (16K, 266 binds) tracked

**Why:** Alacritty 0.13+ removed YAML support entirely; Zellij 0.46 does not read YAML.
Both fossils could never load, but read as canonical in the repo. Alacritty is not
installed on this box - config kept anyway (decision D5) because it is used elsewhere, and
keeping it in TOML is what makes it actually work where the binary exists.

Verified before deleting: no tracked file referenced them; TOML parsed; distinctive values
(`JetBrains Mono NL` x3, `size = 12.0`) matched between old and new.

### P2 - OS alternates `[x]` (done 2026-12-29 22:43)

Convert OS-specific files to yadm alternates so a macOS machine never receives Linux-only
config. `yadm alt` then creates the correct symlink per host.

Time check: this repo already carries an `origin/macos` branch. **Do not** revive it.
Long-lived per-OS branches diverge and rot. Alternates are one branch, filtered at checkout.

Files to rename (`##os.Linux` suffix, then `yadm alt`):

| current path | reason it is Linux-only |
|---|---|
| `.config/autostart/Set caps as ctrl key.desktop` | XDG autostart, no macOS equivalent |
| `.config/autostart/Set resolution to 1920x1200.desktop` | XDG autostart + X11 resolution |
| `.config/rofi/config.rasi` | X11 launcher (macOS would use Alfred/Raycast) |
| `.config/wofi/config` | wofi is Wayland-only |
| `.config/wofi/style.css` | wofi is Wayland-only |
| `.Xresources` | X11 resource DB |
| `.Xdefaults` | X11 resource DB (legacy name) |
| `.local/share/gnome-shell/extensions/switcher@landau.fi/stylesheet.css` | GNOME Shell extension |
| `.config/sublime-text/Packages/User/Default (Linux).sublime-keymap` | filename is literally Linux; macOS uses `Default (OSX).sublime-keymap` |

Steps:

- [x] Acquire write lock
- [x] `yadm mv <path> <path>##os.Linux` for each row above
- [x] `yadm alt` and verify symlinks resolve (`ls -l` on each)
- [x] Confirm the live app config still loads after the symlink swap (all 9 symlinks verified readable)
- [x] Do **not** move `.zshrc` / `.config/zsh/*` here - see decision D3
- [x] Commit + push, record the file list in the log below

Verified by `pi` 2026-12-29 22:50 (second-agent check, same discipline as P1):

| check | result |
|---|---|
| 9 alternates committed | `##os.Linux` x9 |
| live paths are symlinks | 9/9 resolve, zero broken targets |
| content preserved | byte-identical to `a3640e1` |
| `yadm alt` re-run | idempotent, zero churn |
| stray symlinks in other tracked paths | none |
| `##default` variants | none - on Darwin these paths are absent, not wrong |

The last row is the point of the phase: fail by absence, never by wrong content.

Stays common (cross-platform, verified): `.bashrc`, `.bash_aliases`, `.bash_completion`,
`.tmux.conf`, `.tmux/*`, `.vimrc`, `.zshrc`, `.config/zsh/*`, `.gitconfig`,
`.config/bat/config`, `.config/wezterm/wezterm.lua`, `.config/zellij/config.kdl`,
`.config/alacritty/alacritty.toml`, remaining sublime-text files.

### P3 - Expand scope to all safe config `[x]` (done 2026-12-29 23:05)

Add missing but safe configs. Check each for secrets first (section 6).

- [x] `.config/helix/config.toml`
- [x] `.config/mise/config.toml`
- [x] `.config/btop/btop.conf`
- [x] `.config/htop/htoprc`
- [x] `.config/broot/conf.hjson`
- [x] `.config/gh/config.yml` (**not** `hosts.yml` - that holds the token)
- [x] `.ssh/config` - **decision: leave untracked** (38 lines total: only 2 lines are shared `Host *` defaults; 7 personal `Host` entries - splitting adds complexity and `chmod 600` overhead for little payoff; revisit only if shared defaults grow)
- [x] `.config/lazygit/config.yml` (0B empty - skipped)
- [x] `.config/lf/lfrc`
- [x] `.config/nnn/` (runtime/state subdirs: bookmarks, mounts, plugins, sessions - skipped)
- [x] `.config/neofetch/config.conf`
- [x] `.config/tealdeer/config.toml`
- [x] `qterminal.org/qterminal.ini##os.Linux` (Linux-only alternate; removed default `BookmarksFile` user path)
- [x] `~/Scripts`: `24-bit-color.sh`, `colors.sh`, `find-docker-hostname.sh`,
      `list-docker-subnet.sh` (D4)

**Why:** a config you sync but do not use, or use but do not sync, both fail on a new
machine - the first is noise, the second is a surprise. Track what this box actually reads.

### P4 - Clean execution `[x]` (done 2026-12-29 23:09)

- [x] Fix `status.showUntrackedFiles = no` -> `normal` (via `yadm gitconfig`), with a
      `.gitignore` covering `$HOME` noise and sensitive dirs
- [x] Add `.gitignore`: `.ServiceHub/`, `.EasyOCR/model/`, `App/*/data/`, `App/*/*/data/`,
      caches (`.cache/`), `node_modules/`, archive dirs, AI agent state dirs, and noisy/sensitive `.config/*` dirs
- [x] Add `.config/yadm/bootstrap`: post-clone setup (`yadm alt`, `chmod 600` on local secret files, `.zshrc` sanity check)
- [x] bootstrap `chmod 600` on **both** `~/.config/zsh/local.zsh` and `~/.gitconfig.local`
      (verified `-rw-------` on both)
- [x] Update `README.MD` with `##os.*` convention, `local.*` convention, and `yadm bootstrap` usage
- [x] Verify `.config/zsh/.gitignore` already covers `local.zsh` (confirmed: `local.zsh` is listed)

**Why:** `showUntrackedFiles = no` is the root cause of every drift found in the audit.
It makes new configs invisible, so nobody notices something was never tracked. The correct
fix is not "turn it on and drown" - it is "turn it on and teach git what noise is".

### P5 - Organisation `[ ]`

- [ ] Split `.config/zsh/linux.zsh` (136 lines after archiving `kp()`) into modules if it grows again: aliases / tools / docker / kube
- [ ] Fold this file's conventions into `README.MD`, then delete `PLAN.md`
- [ ] Decide fate of `origin/macos` branch on the remote (delete after P2 lands)
- [ ] Decide fate of unused-but-tracked configs (alacritty kept per D5; revisit later)

**Why:** a 227-line single file is where duplicate definitions and dead aliases hide.
Modules make "why is this here" answerable per file.

---

## 4. Ownership map

Use only while unlocked. If your path is not listed, claim it here first.

| area | owner | notes |
|---|---|---|
| `.config/zsh/**`, `.zshrc` | shared - **serialize** | other agent actively editing (zoxide/mise/starship/fzf) |
| `.config/yadm/**`, `PLAN.md`, `.gitignore` | structural agent (`pi`) | |
| `README.MD` | `antigravity` | reassigned after `c7150be`; they own the prose. Structural agent requests convention sections as a patch, does not rewrite |
| OS-alternate renames (P2) | structural agent (`pi`), under lock | |
| Everything else | unclaimed | claim before edit |

---

## 5. Open questions

- [x] `.ssh/config` split shape: decided **leave whole file untracked** (38 lines, only 2 shared `Host *` lines; splitting adds overhead for minimal benefit and risks leaking private hosts/IPs).
- [x] Is `~/.gitconfig.local` (`include.path` target) worth documenting as a tracked
      `example` file so a fresh machine gets a template instead of nothing?
      -> Done in `a54ba85` (`.gitconfig.local.example` + reminder in `common.zsh`).
- [ ] `git-commit-template` and `.mailmap` are referenced by `.gitconfig` but are both
      0 bytes and untracked - delete the references, or track real content?
- [ ] Do we want `yadm encrypt` for the few machine-local secrets, or keep them purely
      untracked? (untracked is simpler; encrypt travels with the repo)

---

## 6. Secrets policy

Never tracked:

| file | reason |
|---|---|
| `.config/zsh/local.zsh` | machine-local env + API keys, `chmod 600` |
| `.gitconfig.local` | machine-specific git config, `chmod 600` |
| `.git-credentials` | plaintext credential store (exists on this box) |
| `.env`, `.env.rc` | environment secrets |
| `.config/gh/hosts.yml` | GitHub OAuth token |
| `.ssh/` keys | private keys |
| `.aws/`, `.gnupg/`, `.config/keepassxc/` | credentials / keyring |

Tracked configs must stay free of these. Audit command:

```
for f in $(yadm ls-files); do
  grep -nEi '(password|secret|api[_-]?key|token|BEGIN [A-Z ]*PRIVATE KEY)' "$f" 2>/dev/null \
    && echo "  ^^ $f"
done
```

---

## 7. Log

| when | actor | commits | what |
|---|---|---|---|
| 2026-12-29 21:31 | pi | `b504ee4` | `.Xresources` Xft.dpi: 96 |
| 2026-12-29 21:31 | pi | `fa40c93` | import generated `fonts.conf` |
| 2026-12-29 21:32 | other agent | `cf8dd8f` | untrack generated `fonts.conf` |
| 2026-12-29 21:39 | pi | `586e8cb` | alacritty yaml -> toml |
| 2026-12-29 21:39 | pi | `31f8efb` | zellij yaml -> kdl |
| 2026-12-29 21:40 | other agent | `f1327f9` | **revert** `b504ee4` (Xft.dpi) |
| 2026-12-29 21:55 | other agent | `16e7d26` | guard zoxide/mise/starship/fzf init |
| 2026-12-29 21:56 | pi | `4d3b03c` | add `PLAN.md` |
| 2026-12-29 21:58 | other agent | `7e20d45` | fix `rename_wezterm_title` and `delete_local_branch` portability |
| 2026-12-29 21:59 | other agent | `ba0addc` | guard `vi` symlink creation and simplify `kp` password read |
| 2026-12-29 22:01 | other agent | `d338b26` | standardize on `mise` in `common.zsh` and drop `asdf` |
| 2026-12-29 22:02 | other agent | `0016c7b` | add `mattn/emmet-vim` plugin for Tab mapping |
| 2026-12-29 22:05 | other agent | `c7150be` | update `README.MD` (zsh layout, `mise`, `gitconfig.local`, tmux) |
| 2026-12-29 22:29 | other agent | `eacd093` | archive `kp()` to `.config/zsh/archive/kp.zsh` with `KP_DB_PATH` |
| 2026-12-29 22:30 | other agent | `db71f95` | replace hardcoded `/home/ibnumalik/` paths with `~` and `$HOME` |
| 2026-12-29 22:32 | other agent | `041567c` | make `linux.zsh` header comment generic |
| 2026-12-29 22:33 | other agent | `a54ba85` | move git identity/author aliases to `.gitconfig.local` + add `.gitconfig.local.example` |
| 2026-12-29 22:41 | other agent | `a3640e1` | refresh `PLAN.md` with completed commits and updated counts |
| 2026-12-29 22:43 | antigravity | `7f1c398` | acquire write lock for P2 |
| 2026-12-29 22:43 | antigravity | `aee8646` | P2: rename 9 Linux-only files to `##os.Linux` and run `yadm alt` |
| 2026-12-29 22:44 | antigravity | `4ad3ce8` | release write lock after P2 |
| 2026-12-29 22:53 | antigravity | `ae49642` | P3 Batch A: track helix, mise, gh, tealdeer configs |
| 2026-12-29 22:53 | antigravity | `fd1a043` | P3 Batch A: track btop, htop, lf configs |
| 2026-12-29 22:53 | antigravity | `bbe44cc` | P3 Batch A: track 4 safe helper scripts in `Scripts/` |
| 2026-12-29 22:53 | antigravity | `e13fddf` | record P3 Batch A progress in `PLAN.md` |
| 2026-12-29 22:55 | antigravity | `1244dd7` | P3 Batch B: track broot, neofetch, and `qterminal.ini##os.Linux` |
| 2026-12-29 23:05 | antigravity | (this commit) | mark P3 done; document `.ssh/config` untracked decision |
| 2026-12-29 22:53 | antigravity | `e13fddf` | record P3 Batch A progress in `PLAN.md` |
| 2026-12-29 22:55 | antigravity | `1244dd7` | P3 Batch B: track broot, neofetch, and `qterminal.ini##os.Linux` |
| 2026-12-29 23:01 | pi | `d7d0301` | plan: amend section 4 ownership, P4 bootstrap `chmod 600`, record P2 verification |
| 2026-12-29 23:05 | antigravity | `4db9691` | mark P3 done; document `.ssh/config` untracked decision |
| 2026-12-29 23:08 | antigravity | `39983e3` | acquire write lock for P4 |
| 2026-12-29 23:09 | antigravity | (this commit) | P4: add `.gitignore`, `.config/yadm/bootstrap`, enable `showUntrackedFiles`, update `README.MD` |
