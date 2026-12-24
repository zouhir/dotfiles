# Agent Instructions

## Overview

Personal dotfiles for a MacBook, managed with chezmoi. Everything uses the **TokyoNight Night** color scheme. No work configuration belongs in this public repo.

## Layout

`.chezmoiroot` points chezmoi at `home/`. Everything outside `home/` is repo documentation.

- `home/dot_config/<tool>/` — tool configs, using chezmoi's naming (`dot_`, `private_`, `.tmpl`)
- `home/dot_zshenv`, `home/dot_zprofile`, `home/dot_profile` — minimal POSIX/zsh `PATH` so non-interactive AI coding agents resolve `mise` shims and Homebrew tools
- `home/.chezmoidata/packages.yaml` — macOS GUI casks and minimal OS packages (`fish`, `git`, `tmux`) from Homebrew
- `home/dot_config/mise/config.toml` — all CLI tools and language runtimes
- `home/.chezmoiscripts/{common,darwin}/` — setup scripts, numbered by run order

## Adding a New Tool

1. Add CLI tools and language runtimes to `home/dot_config/mise/config.toml`. Use `packages.yaml` only for macOS GUI apps, fonts, and OS-level tools unavailable in `mise`.
2. Add its config under `home/dot_config/`.
3. Use a `.tmpl` file only when the file needs chezmoi data or logic.

## Key Constraints

- Keep v2 small. Prefer upstream defaults, and don't copy settings that match them.
- Never commit secrets, private keys, or host details.
- **Keep 1Password out of Git and GitHub SSH runtime paths.** Never wire `op-ssh-sign` into `dot_gitconfig` or 1Password's `IdentityAgent` into `github.com` or `Host *` — `setup-auth` pulls the shared key from 1Password to `~/.ssh/id_ed25519` once per Mac so agents never hit 1Password prompts. 1Password's `IdentityAgent` is scoped strictly to `Host *-prod` so production servers stay behind Touch ID.
- The git user name is `zouhir` and the email is `zouhir.chahoud@gmail.com`. Do not change them in `home/dot_gitconfig`.
- New configs must use TokyoNight Night where applicable.
