# ibnumalik's dotfiles

A place to synchronize the configuration file for cli app, such as git, tmux and vim. Hopefully this will create a seamless experience when a new dev environment is created. Instead of setting up everything again, just clone this repo and everything will feel like home.

## Usage

Use `yadm` to manage dotfiles. The reason being is, it is easy to setup and the underlying usage is basically just git. So, before we can begin using our dotfiles, kindly install `yadm` so we can just clone it to the machine and use it right away.

### Tips

Clone the repo using ssh url.

```bash
yadm clone git@github.com:ibnumalik/dotfiles.git
```

### Post-clone bootstrap

After cloning on a new machine, run:

```bash
yadm bootstrap
```

This runs `yadm alt`, sets `chmod 600` on local secret files (`~/.config/zsh/local.zsh` and `~/.gitconfig.local`), checks `~/.zshrc`, and prints optional next steps (`:PlugInstall`, tmux plugins, `mise install`).

### OS alternates (`##os.*`)

Platform-specific files live on the same `master` branch using `yadm` alternate suffixes (e.g. `.Xresources##os.Linux`, `qterminal.ini##os.Linux`). Running `yadm alt` symlinks the matching files on Linux and skips them on macOS.

### Machine-local files (`local.*`)

Private or machine-specific values stay untracked with `chmod 600`:
- `~/.config/zsh/local.zsh` — machine-only shell overrides and secrets
- `~/.gitconfig.local` — git identity, author aliases, and host-specific settings (copy from `~/.gitconfig.local.example`)

## Fonts

This are the fonts used by our apps.

- SauceCodePro Nerd Font
- JetBrains Mono
- Fira Code

## ZSH

`~/.zshrc` is a thin entrypoint that loads configs from `~/.config/zsh/` in order:

- `common.zsh` — shared settings, completion cache, aliases, helper functions, `mise`, and `zoxide`
- `darwin.zsh` — macOS-specific config (`starship`, Homebrew `fzf`, Antigravity paths)
- `linux.zsh` — Linux-specific config (`fzf`, `trash-cli` `rm` wrapper, `powerline-go`, `kp`, etc.)
- `local.zsh` — machine-only overrides and secrets (untracked, keep `chmod 600`)

Tool initializers (`zoxide`, `mise`, `starship`, `fzf`) are guarded so opening a shell on a fresh machine won't print errors if a tool isn't installed yet.

### Runtime versions

Standardized on [`mise`](https://mise.jdx.dev/) across macOS and Linux (replacing `asdf`).

## rofi

Rofi, like dmenu, will provide the user with a textual list of options where one or more can be selected. This can either be running an application, selecting a window, or options provided by an external script.

### Notes
Really wanted to use rofi, but wayland does not support it. And the alternative is not good enough.
Currently, I use gnome extension launcher to switch apps or launch app.

### Usage

```bash
rofi -show window
```

### Shortcut

Set global shortcut to <kbd>ctrl</kbd> <kbd>space</kbd>

## tmux

tmux is a terminal multiplexer. It lets you switch easily between several programs in one terminal, detach them (they keep running in the background) and reattach them to a different terminal.

Q: Why use tmux?

A: Use tmux to have consistent cli experience accross platform. You just need to learn shortcut once and use it everywhere.

### tmux plugin manager

In the config file we are using tmux plugin manager. So, after installing tmux, install tpm to get started.

1. Clone TPM

   ```bash
   $ git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
   ```

2. Reload tmux config to activate tpm

   Activate command by pressing `prefix` and type `:source ~/.tmux.conf`

3. Install plugins

   Press `prefix` + <kbd>I</kbd> (capital i, as in Install) to fetch the plugin.

### List of tmux plugins used

1. nord tmux
2. tmux resurrect
3. tmux yank

### tmux shortcut keys

The shortcut that is defined in the config files. If the list is growing, maybe we should move it to somewhere accessible to read.

1. Default prefix key is <kbd>ctrl</kbd> + <kbd>b</kbd>. But we change it to <kbd>ctrl</kbd> + <kbd>a</kbd> because its easier to reach. So, whenever we refer to `prefix`, its <kbd>ctrl</kbd> + <kbd>a</kbd>.

2. Split panes

   - horizontally: `prefix` then, <kbd>|</kbd>
   - vertically: `prefix` then, <kbd>-</kbd>

3. Switching between windows

   - previous window: `prefix` then, <kbd>ctrl</kbd> + <kbd>p</kbd>
   - next window: `prefix` then, <kbd>ctrl</kbd> + <kbd>n</kbd>

4. Clipboard (OSC 52)
   - Uses `~/.tmux/osc52-yank.sh` (and `osc52-yank-nl.sh` to strip newlines) with portable `base64 | tr -d '\n'` so yanking works over SSH on both macOS and Linux.

5. Swap windows
   - `Ctrl` + `Shift` + `Left` / `Right`

6. Config
   - reload config file: `prefix` then, <kbd>r</kbd>
   - edit config file at right side: `prefix` then, <kbd>M</kbd>

### TODO

To research if its possible to automate the tmux init setup, like vim.

## vim

Vim is a highly configurable text editor built to make creating and changing any kind of text very efficient. It is included as "vi" with most UNIX systems and with Apple OS X.

### vim plug

vim plug is vim plugin manager. It is used to install vim plugins. Vim plug replace vim vundle used previously.

#### Installing plugins:

`vim-plug` is automatically installed by `.vimrc`. Run `:PlugInstall` in Vim on a new machine (or after adding a plugin like `emmet-vim`).

## git

This app need to present to give enjoyable working experience.

1. vim

### commit

When committing, git uses `~/Scripts/.git-commit-template` (and mailmap at `~/Scripts/.mailmap`).

### machine-local overrides

`~/.gitconfig` includes `~/.gitconfig.local` (untracked by `yadm`). Put machine-specific settings there — for example `[diff] external = difft` or host-specific credential helpers.

## bat

Configured in `~/.config/bat/config` with separate dark (`Nord`) and light (`GitHub`) themes.

## keyboard

swap <kbd>ctrl</kbd> with <kbd>CapsLk</kbd>.

```bash
setxkbmap -option ctrl:swapcaps
```

## scripts

Convenient script.

### startup

Setup notification sound. clone gaudible git@github.com:dbazile/gaudible.git
Start greenclip

**swap ctrl and caps**
Use Gnome Tweaks to swaps the keys. Under Keyboard&Mouse > Additional Layout Options > Ctrl position > Swap Ctrl and Caps Lock
