# darwin.zsh — macOS-specific config (MacBook)

## Homebrew
export HOMEBREW_CASK_OPTS="--appdir=$HOME/Applications --fontdir=$HOME/Library/Fonts"

## Go
export GOPATH=$HOME/go
path+=($GOPATH/bin)

## VS Code CLI
[[ -d "/Applications/Visual Studio Code.app/Contents/Resources/app/bin" ]] && \
  export PATH="/Applications/Visual Studio Code.app/Contents/Resources/app/bin:$PATH"

## Bun
if [[ -d "$HOME/.bun" ]]; then
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
  [[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"
fi

## Eza
export EZA_CONFIG_DIR="$HOME/.config/eza"

## Editor
export EDITOR=hx

## Prompt & plugins
(( $+commands[starship] )) && eval "$(starship init zsh)"
[[ -n "$HOMEBREW_PREFIX" && -f "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
  source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

## fzf (homebrew version supports zsh integration)
(( $+commands[fzf] )) && source <(fzf --zsh)

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# Added by Antigravity IDE
export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"
