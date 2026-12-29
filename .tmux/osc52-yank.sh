#!/bin/bash
# OSC 52 clipboard yank — works over SSH to any terminal that supports it
# (iTerm2, Terminal.app, Kitty, etc.)
data=$(base64 | tr -d '\n')
printf "\033]52;c;%s\a" "$data"
