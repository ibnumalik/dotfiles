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

## fpath: add extra completion/function dirs if they exist
for _dir in ~/.zsh/completions ~/.zsh/functions ~/.zsh/completion; do
  [[ -d "$_dir" ]] && fpath+=("$_dir")
done
unset _dir

# https://wiki.archlinux.org/title/zsh#Command_completion
# should autoload after fpath; use compinit -C when cache is < 24h old
autoload -Uz compinit
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit -i
else
  compinit -C
fi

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
  echo "\x1b]1337;SetUserVar=panetitle=$(echo -n $1 | base64)\x07"
}

function delete_local_branch {
  git branch -vv | awk '/: gone]/{print $1}' | xargs git branch -D
}

function delete_branch_bulk {
  git branch --no-color | fzf -m | xargs -I {} git branch -D '{}'
}

## bat as manpager
export MANROFFOPT='-c'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

## zoxide (smarter cd: z / zi)
eval "$(zoxide init zsh)"
