# Thin entrypoint — the real config lives in ~/.config/zsh/
#   common.zsh  shared between all machines
#   darwin.zsh  macOS specifics
#   linux.zsh   Linux specifics

case "$OSTYPE" in
  darwin*) _zsh_os=darwin ;;
  linux*)  _zsh_os=linux ;;
  *)       _zsh_os="" ;;
esac

for _zsh_part in common ${_zsh_os:+$_zsh_os}; do
  [[ -f "$HOME/.config/zsh/$_zsh_part.zsh" ]] && source "$HOME/.config/zsh/$_zsh_part.zsh"
done

unset _zsh_os _zsh_part
