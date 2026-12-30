# linux.zsh — Linux-specific config loader
# Individual modules live in ~/.config/zsh/linux.d/

for _mod in "$HOME/.config/zsh/linux.d/"*.zsh(N); do
  source "$_mod"
done
unset _mod

## Insync backup reminder (added 2026-12-04). Shows on login from 2027-01-03 until the folder is deleted.
if [[ -o interactive && -d ~/insync-removed-2026-12-04 && $(date +%Y%m%d) -ge 20270103 ]]; then
  print -P "%F{yellow}Reminder:%f delete ~/insync-removed-2026-12-04 (old Insync duplicates) if nothing is missing"
fi
