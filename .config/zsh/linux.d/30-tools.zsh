# CLI tool integrations and completions (Linux)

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

## broot launcher
if [ -d "$HOME/.config/broot/launcher/bash" ]; then
  source "$HOME/.config/broot/launcher/bash/br"
fi

## bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

## tabtab source for packages
[[ -f ~/.config/tabtab/zsh/__tabtab.zsh ]] && . ~/.config/tabtab/zsh/__tabtab.zsh || true
