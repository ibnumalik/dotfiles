# mise: cached global tools; mise itself only runs on entering a project with its own versions.
# (Launching mise costs ~0.17s; `mise activate` does it at startup and on every prompt.)
# Run `mise-refresh` after installing/upgrading tools or editing a project's versions.
_mise_cache="$HOME/.cache/mise-static.zsh"
_mise_project=""

_mise_strip() {
  path=(${path:#$HOME/.local/share/mise/installs/*})
  unset JAVA_HOME GOROOT GOBIN
}

_mise_global() {
  if [[ ! -s $_mise_cache || $HOME/.tool-versions -nt $_mise_cache || $HOME/.config/mise/config.toml -nt $_mise_cache ]]; then
    local bins vars
    mkdir -p "${_mise_cache:h}"
    bins=$(cd -q "$HOME" && command mise bin-paths) && [[ -n $bins ]] || return 1
    vars=$(cd -q "$HOME" && command mise env -s zsh) || return 1
    {
      print -r -- "path=(${(@q)${(f)bins}} \$path)"
      print -rl -- ${${(f)vars}:#export PATH=*}
    } > "$_mise_cache.$$" && mv -f "$_mise_cache.$$" "$_mise_cache"
  fi
  _mise_strip
  source "$_mise_cache"
}

_mise_chpwd() {
  local d=$PWD found=""
  while [[ $d != / && $d != $HOME ]]; do
    if [[ -e $d/.tool-versions || -e $d/mise.toml || -e $d/.mise.toml || -e $d/.nvmrc || -e $d/.node-version ]]; then found=$d; break; fi
    d=${d:h}
  done
  [[ $found == $_mise_project ]] && return
  _mise_project=$found
  if [[ -n $found ]]; then
    _mise_strip
    eval "$(command mise env -s zsh)"
  else
    _mise_global
  fi
}

mise-refresh() { rm -f "$_mise_cache"; _mise_global; _mise_project=""; _mise_chpwd }

_mise_global
_mise_chpwd
autoload -Uz add-zsh-hook && add-zsh-hook chpwd _mise_chpwd
