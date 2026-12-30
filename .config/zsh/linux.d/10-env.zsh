# Environment variables, PATH additions, and editor defaults (Linux)

## Go
export GOPATH="$HOME/.local/share/go"
path+=("$GOPATH/bin")

## Rust & Bun
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.bun/bin:$PATH"

## pnpm
if [ -d "$HOME/.local/share/pnpm" ]; then
  export PNPM_HOME="$HOME/.local/share/pnpm"
  export PATH="$PNPM_HOME:$PATH"
fi

## dotnet
export DOTNET_ROOT="$HOME/.dotnet"
export PATH="$PATH:$DOTNET_ROOT:$DOTNET_ROOT/tools"

## opencode
export PATH="$HOME/.opencode/bin:$PATH"

[[ -n "$STUB_DIR" ]] && export PATH="$STUB_DIR:$PATH"

## App / tool env vars
export HERMES_TUI_DIR="$HOME/.hermes/hermes-agent/ui-tui"
export QT_QPA_PLATFORMTHEME='gnome'
export CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1 # https://cache-tax.karanbansal.in/

## Default pager & editor
export PAGER="bat"
export EDITOR=vim

if (( ! $+commands[vi] && $+commands[vim] )); then
  mkdir -p "$HOME/.local/bin"
  ln -sf "$commands[vim]" "$HOME/.local/bin/vi"
fi
