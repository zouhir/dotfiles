#!/bin/bash
set -euo pipefail

# Pick up the Tailscale drop-in in ~/.config/systemd/user/rex.service.d/.
systemctl --user daemon-reload

# Start the personal Rex server at boot and keep it running after logout.
rex server install

# Give Claude Code and Codex the Rex skill and its session hook.
rex skill setup
