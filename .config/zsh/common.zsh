# common.zsh — shared zsh config (synced to macOS + Linux via yadm)
# OS-specific parts live in darwin.zsh / linux.zsh, loaded by ~/.zshrc

## History
HISTFILE=~/.histfile
HISTSIZE=50000
SAVEHIST=50000
setopt autocd autopushd pushdignoredups append_history share_history
setopt hist_ignore_all_dups hist_reduce_blanks hist_save_no_dups

## Shell behavior
unsetopt beep
# Fix terminals that report a dumb TERM (e.g. some ssh/emacs/tramp sessions)
[[ $TERM == dumb || -z "$TERM" ]] && export TERM=xterm-256color

## Completion
# Autocomplete will expand lowercase to uppercase
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
# Arrow-key driven completion menu
zstyle ':completion:*' menu select

## fpath: prepend extra completion/function dirs if they exist (deduplicated)
typeset -U fpath
for _dir in ~/.zsh/completion ~/.zsh/functions ~/.zsh/completions; do
  [[ -d "$_dir" ]] && fpath=("$_dir" $fpath)
done
unset _dir

# https://wiki.archlinux.org/title/zsh#Command_completion
# should autoload after fpath; use compinit -C when cache is < 24h old
autoload -Uz compinit
_zcomp=(~/.zcompdump(Nmh-24))
if (( $#_zcomp )); then
  compinit -C
else
  compinit -i
  touch ~/.zcompdump
fi
unset _zcomp

# Auto-load custom functions from ~/.zsh/functions
if [ -d "$HOME/.zsh/functions" ]; then
  for _func in "$HOME/.zsh/functions"/*(N:t); do
    autoload -Uz "$_func"
  done
fi
unset _func

## Path
export PATH="$HOME/.local/bin:$PATH"
export PATH="/usr/local/go/bin:$PATH"

## Aliases
alias sc="source $HOME/.zshrc"
alias lsc="eza --icons"
alias etree="eza --tree -I \"node_modules\""
alias el="eza -la"
alias lss="eza --icons"
alias elg="eza -la --group-directories-first"
alias ezag="eza --group-directories-first"
alias eld="eza -la -s=modified"
alias path='echo $PATH | tr ":" "\n" | nl'
alias fpath='echo $FPATH | tr ":" "\n" | nl' # FPATH The search path for function definitions.
alias u="ultralist"
alias d='dirs -v | fzf' # fzf over the directory stack
alias sail='bash vendor/bin/sail' # Laravel sail. Only can be used in Laravel project directory.
alias dush="du -sh * | sort -h" # List all files and directories size in human readable format.
alias preview-tree="fzf --preview 'bat --style numbers,changes --color=always {} | head -500'"

## Functions

# run npm script (requires jq) / allow to pass args
fns() {
  local script
  script=$(jq -r '.scripts | keys[]' package.json | sort | fzf) && npm run "$script" "$@"
}

function rename_wezterm_title {
  printf '\x1b]1337;SetUserVar=panetitle=%s\x07' "$(printf '%s' "$1" | base64 | tr -d '\n')"
}

function delete_local_branch {
  local -a branches
  branches=(${(f)"$(git branch -vv | awk '/: gone]/{print $1}')"})
  (( ${#branches} )) && git branch -d -- "${branches[@]}"
}

function delete_branch_bulk {
  git branch --no-color | fzf -m | xargs -I {} git branch -d '{}'
}

## bat as manpager
export MANROFFOPT='-c'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

## mise (replaces asdf) — prefer cached mise.zsh when present
if (( $+commands[mise] )); then
  if [[ -f "$HOME/.config/zsh/mise.zsh" ]]; then
    source "$HOME/.config/zsh/mise.zsh"
  else
    eval "$(mise activate zsh)"
  fi
fi

## zoxide (smarter cd: z / zi)
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

## Remind to create ~/.gitconfig.local on a new machine
if [[ -o interactive && ! -f "$HOME/.gitconfig.local" ]]; then
  print -P "%F{yellow}Note:%f create ~/.gitconfig.local from ~/.gitconfig.local.example"
fi
