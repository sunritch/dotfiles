#!/bin/sh
# SSH setup (safe to re-run): private dirs, the untracked per-machine include, and
# no group/world write on the tracked config (ssh may refuse a config others can write).
set -eu
(umask 077; mkdir -p "$HOME/.ssh/cm"; touch "$HOME/.ssh/config.local")
chmod 700 "$HOME/.ssh" "$HOME/.ssh/cm"; chmod 600 "$HOME/.ssh/config.local"
chmod go-w "$HOME/.ssh/config"
echo 'setup: complete'
