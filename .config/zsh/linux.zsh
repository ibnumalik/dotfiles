# linux.zsh — Linux-specific config (optiplex7040 homelab, Arch)

## Go
export GOPATH=$HOME/.local/share/go
path+=($GOPATH/bin)

export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.bun/bin:$PATH"

## HERMES_TUI_DIR — skip npm install + esbuild on every TUI launch
export HERMES_TUI_DIR="$HOME/.hermes/hermes-agent/ui-tui"

## fzf (packaged key-bindings/completion scripts)
if [ -d /usr/share/fzf ]; then
  source /usr/share/fzf/key-bindings.zsh
  source /usr/share/fzf/completion.zsh
  export FZF_DEFAULT_OPTS='--height 80% --layout=reverse'
  export FZF_DEFAULT_COMMAND='fd --type f'

  # Use fd to generate the fzf list for directory completion
  _fzf_compgen_dir() {
    fd --type d --follow --exclude ".git" . "$1"
  }
fi

## rm -> freedesktop trash (undo with `undelete`, inspect with `rmbin`)
rm() {
  local -a files
  local a eoo=0
  for a in "$@"; do
    # everything after `--` is a filename, flags or not
    if (( eoo )); then files+=("$a"); continue; fi
    case $a in
      --) eoo=1; continue ;;
      # swallow rm-only flags: -r -rf -f -v ... (every char after '-' is an rm flag)
      -[rRfiIvd]*)
        [[ ${a//[rRfiIvd]/} == - ]] && continue ;;
      --force|--recursive|--interactive|--verbose|--one-file-system|--preserve-root|--no-preserve-root) continue ;;
    esac
    files+=("$a")
  done
  if (( ! ${#files} )); then
    print -u2 "rm: missing operand"
    return 1
  fi
  if (( $+commands[trash-put] )); then
    trash-put -- "${files[@]}" && print -P "%F{240}→ trashed: ${(j: :)files}%f"
  else
    print -u2 "trash-cli not installed, using real rm"
    command rm -r -- "${files[@]}"
  fi
}
alias undelete='trash-restore' # interactive restore (pick from list)
alias rmbin='trash-list'       # what's currently in the bin
alias rmpurge='trash-empty'    # permanently empty the bin

## distrobox
alias db="distrobox"

## Make QT app look like gnome app
export QT_QPA_PLATFORMTHEME='gnome'

## Prompt: powerline-go (starship is not installed here)
powerline_precmd() {
    if command -v powerline-go &> /dev/null; then
      PS1="$(powerline-go -error $? -jobs ${${(%):%j}:-0} -hostname-only-if-ssh -cwd-mode dironly)"
    elif test -f $GOPATH/bin/powerline-go; then
      PS1="$($GOPATH/bin/powerline-go -error $? -jobs ${${(%):%j}:-0})"
    fi

    # Uncomment the following line to automatically clear errors after showing
    # them once. This not only clears the error for powerline-go, but also for
    # everything else you run in that shell. Don't enable this if you're not
    # sure this is what you want.

    #set "?"
}

install_powerline_precmd() {
  for s in "${precmd_functions[@]}"; do
    if [ "$s" = "powerline_precmd" ]; then
      return
    fi
  done
  precmd_functions+=(powerline_precmd)
}

install_powerline_precmd

if (( ! $+commands[vi] && $+commands[vim] )); then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$commands[vim]" "$HOME/.local/bin/vi"
fi

export PAGER="bat"
export EDITOR=vim

## pnpm
if [ -d "$HOME/.local/share/pnpm" ]; then
  export PNPM_HOME="$HOME/.local/share/pnpm"
  export PATH="$PNPM_HOME:$PATH"
fi

if [ -d "$HOME/.config/broot/launcher/bash" ]; then
  source "$HOME/.config/broot/launcher/bash/br"
fi

## dotnet
export DOTNET_ROOT=$HOME/.dotnet
export PATH=$PATH:$DOTNET_ROOT:$DOTNET_ROOT/tools

[[ -n "$STUB_DIR" ]] && export PATH="$STUB_DIR:$PATH"

## bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

## opencode
export PATH="$HOME/.opencode/bin:$PATH"

## Arch: update pacman mirrorlist
update_mirrorlist() {
  cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.`date +'%d%m%Y'`.bak
  reflector --country 'Singapore' --verbose --latest 5 --sort rate --save /etc/pacman.d/mirrorlist
}

## tabtab source for packages
# uninstall by removing these lines
[[ -f ~/.config/tabtab/zsh/__tabtab.zsh ]] && . ~/.config/tabtab/zsh/__tabtab.zsh || true

## Cache tax for claude https://cache-tax.karanbansal.in/
export CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1

## Insync backup reminder (added 2026-12-04). Shows on login from 2027-01-03 until the folder is deleted.
if [[ -o interactive && -d ~/insync-removed-2026-12-04 && $(date +%Y%m%d) -ge 20270103 ]]; then
  print -P "%F{yellow}Reminder:%f delete ~/insync-removed-2026-12-04 (old Insync duplicates) if nothing is missing"
fi
