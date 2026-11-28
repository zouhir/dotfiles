#!/bin/bash
set -euo pipefail

# Toshy makes shortcuts follow macOS: Cmd+C/V/Q/W, and Cmd or Option with the
# arrow keys. chezmoi fetches its source (see .chezmoiexternal.toml.tmpl), but
# the installer asks questions and sets up the Plasma session, so this runs on
# every apply until it finds a terminal inside the desktop.
config="$HOME/.config/toshy/toshy_config.py"
if [ ! -e "$config" ]; then
  if [ ! -t 0 ] || [ -z "${XDG_CURRENT_DESKTOP:-}" ]; then
    echo "Toshy needs a terminal inside the desktop session; skipping for now" >&2
    exit 0
  fi
  "$HOME/.local/share/toshy/setup_toshy.py" install
fi

# Toshy takes the HHKB for a PC keyboard, which puts Cmd on the Alt key.
# This block of its config survives Toshy upgrades.
if ! grep -q "HHKB-Hybrid" "$config"; then
  sed -i "/^keyboards_UserCustom_dct = {/a\\    'PFU Limited HHKB-Hybrid': 'Apple', 'PFU Limited HHKB-Hybrid Keyboard': 'Apple'," "$config"
  systemctl --user restart toshy-config.service
fi
