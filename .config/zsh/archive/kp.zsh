# Archived: superseded by keepassxc-tui. Kept for reference.
# Usage: KP_DB_PATH=/path/to/vault.kdbx kp
kp() {
    local DB_PATH="${KP_DB_PATH:-}"
    if [ -z "$DB_PATH" ]; then
        echo "Set KP_DB_PATH to your KeePassXC database file." >&2
        return 1
    fi
    local TIMEOUT_SEC=300

    # Colors
    local C_CYAN='\033[1;36m'
    local C_GREEN='\033[1;32m'
    local C_RED='\033[1;31m'
    local C_RESET='\033[0m'
    local C_BOLD='\033[1m'

    # 1. Ask for password once
    echo -n "Master Password: "
    read -s KPPASS
    echo ""
    echo -e "${C_CYAN}Unlocking database...${C_RESET}"

    # 2. Fetch list ONCE
    local entries=$(echo "$KPPASS" | keepassxc-cli ls -R -f "$DB_PATH" 2>/dev/null)

    if [ $? -ne 0 ] || [ -z "$entries" ]; then
        echo -e "${C_RED}Incorrect password or database empty.${C_RESET}"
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
            echo -e "${C_GREEN}Session closed.${C_RESET}"
            break
        fi

        clear
        echo -e "${C_CYAN}════════════════════════════════════════════════${C_RESET}"
        echo -e " ENTRY: ${C_BOLD}$selected${C_RESET}"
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
            echo -e "\n${C_RED}Session timed out.${C_RESET}"
            break
        fi
    done

    unset KPPASS
    clear
}
