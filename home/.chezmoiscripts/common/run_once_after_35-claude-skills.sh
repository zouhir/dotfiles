#!/bin/bash
set -euo pipefail

# Personal Claude Code skills live in their own repo and are symlinked into
# ~/.claude/skills/. Clone over HTTPS because the 1Password SSH agent isn't
# set up yet on a fresh machine. Pushes still go over SSH.
repo="$HOME/Projects/skills"
if [ ! -d "$repo" ]; then
  git clone https://github.com/zouhir/skills.git "$repo"
  git -C "$repo" remote set-url --push origin git@github.com:zouhir/skills.git
fi
make -C "$repo" link
