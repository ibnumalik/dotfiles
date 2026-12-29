# darwin.zsh — macOS-specific config (MacBook)

## Go
export GOPATH=$HOME/go
path+=($GOPATH/bin)

## Editor
export EDITOR=hx

## Prompt
(( $+commands[starship] )) && eval "$(starship init zsh)"

## fzf (homebrew version supports zsh integration)
(( $+commands[fzf] )) && source <(fzf --zsh)

## asdf
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# Added by Antigravity IDE
export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"
