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

## mise (replaces asdf)
(( $+commands[mise] )) && eval "$(mise activate zsh)"

if ! type vi > /dev/null; then
    echo "vi not exist"
    ln -s /usr/bin/vim $HOME/.local/bin/vi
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

## kp: browse a KeePassXC vault with fzf (keepassxc-cli)
kp() {
    local DB_PATH="$HOME/Insync/ibnumalikmy@gmail.com/Google Drive/shaiful.kdbx"
    local TIMEOUT_SEC=300

    # Colors
    local C_CYAN='\033[1;36m'
    local C_GREEN='\033[1;32m'
    local C_RED='\033[1;31m'
    local C_RESET='\033[0m'
    local C_BOLD='\033[1m'

    # 1. Ask for password once
    echo -n "Master Password: "
    # Zsh/Bash compatible silent read
    if [ -n "$ZSH_VERSION" ]; then
        read -s KPPASS
    else
        read -s KPPASS
    fi
    echo ""
    echo -e "${C_CYAN}🔓 Unlocking database...${C_RESET}"

    # 2. Fetch list ONCE
    local entries=$(echo "$KPPASS" | keepassxc-cli ls -R -f "$DB_PATH" 2>/dev/null)

    if [ $? -ne 0 ] || [ -z "$entries" ]; then
        echo -e "${C_RED}❌ Incorrect password or database empty.${C_RESET}"
        unset KPPASS
        return 1
    fi

    # 3. The Loop
    while true; do
        local selected=$(echo "$entries" | fzf \
            --height 40% \
            --layout=reverse \
            --border \
            --header="ESC to Quit" \
            --prompt="Search Vault > ")

        if [ -z "$selected" ]; then
            echo -e "${C_GREEN}Session closed. Bye! 👋${C_RESET}"
            break
        fi

        clear
        echo -e "${C_CYAN}════════════════════════════════════════════════${C_RESET}"
        echo -e " 🔐 ENTRY: ${C_BOLD}$selected${C_RESET}"
        echo -e "${C_CYAN}════════════════════════════════════════════════${C_RESET}"

        # 4. Fetch and Format Data
        echo "$KPPASS" | keepassxc-cli show -s "$DB_PATH" "$selected" | while IFS=: read -r key value; do
            if [ -n "$key" ] && [ -n "$value" ]; then
                clean_val=$(echo "$value" | sed 's/^[[:space:]]*//')
                printf "${C_GREEN}%-12s${C_RESET} : %s\n" "$key" "$clean_val"
            fi
        done

        echo -e "${C_CYAN}════════════════════════════════════════════════${C_RESET}"
        echo -e "${C_RED}(Auto-closing in $((TIMEOUT_SEC/60)) mins)${C_RESET}"

        echo -n "Press any key to search again..."

        # 5. Wait for input (SHELL DETECTION FIX)
        # We explicitly force reading from the terminal (/dev/tty) to ignore stdin pipe noise
        if [ -n "$ZSH_VERSION" ]; then
            # Zsh specific: -k 1 (one char), -s (silent), -t (timeout)
            read -k 1 -s -t $TIMEOUT_SEC < /dev/tty
        else
            # Bash specific: -n 1 (one char), -s (silent), -t (timeout)
            read -n 1 -s -t $TIMEOUT_SEC < /dev/tty
        fi

        # Capture exit code immediately after read
        local exit_code=$?

        # 6. Handle Timeout (Zsh returns 1 on timeout, Bash > 128)
        if [ $exit_code -ne 0 ]; then
             echo -e "\n${C_RED}⏳ Session timed out.${C_RESET}"
             break
        fi
    done

    unset KPPASS
    clear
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
