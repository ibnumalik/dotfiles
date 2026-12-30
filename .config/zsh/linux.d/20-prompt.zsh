# Prompt: powerline-go (Linux)

powerline_precmd() {
  if command -v powerline-go &> /dev/null; then
    PS1="$(powerline-go -error $? -jobs ${${(%):%j}:-0} -hostname-only-if-ssh -cwd-mode dironly)"
  elif test -f "$GOPATH/bin/powerline-go"; then
    PS1="$($GOPATH/bin/powerline-go -error $? -jobs ${${(%):%j}:-0})"
  fi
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
