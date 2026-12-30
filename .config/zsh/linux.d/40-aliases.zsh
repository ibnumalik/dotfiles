# Aliases and helper functions (Linux)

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

## Arch: update pacman mirrorlist
update_mirrorlist() {
  cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.`date +'%d%m%Y'`.bak
  reflector --country 'Singapore' --verbose --latest 5 --sort rate --save /etc/pacman.d/mirrorlist
}
