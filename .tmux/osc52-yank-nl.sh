#!/bin/bash
# OSC 52 clipboard yank — strips trailing newline first
data=$(tr -d '\n' | base64 | tr -d '\n')
printf "\033]52;c;%s\a" "$data"
