# dotfiles

Personal setup for a MacBook and a Fedora Workstation Framework Desktop, managed with [chezmoi](https://www.chezmoi.io/). Uses fish, Ghostty, Neovim (LazyVim), mise and 1Password, all in TokyoNight Night.

## Install

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply zouhir
```

This installs packages, tools and configs, then applies system settings. It asks for your password when needed, and Homebrew may ask to install the Xcode Command Line Tools.

## After sign-in

These steps can't be scripted:

1. Open 1Password and sign in.
2. In **Settings → Developer**, turn on the SSH agent and CLI integration.
3. Restore SSH host details:

   ```bash
   op read "op://Personal/ssh-hosts/notesPlain" > ~/.ssh/config.local
   chmod 600 ~/.ssh/config.local
   ```

4. On macOS, create nine desktops in Mission Control so `Ctrl+1–9` works.
5. On Fedora, reboot so the GPU memory limit applies.
6. On Fedora, run `rex server status` and open its sign-in link to add Rex to the tailnet.
7. On Fedora, create its own SSH key, so Rex sessions you reach from another machine don't wait on 1Password:

   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_fedora -C fedora
   ```

   Add the public key to GitHub as both an authentication key and a signing key, to `home/private_dot_ssh/allowed_signers`, and to the prod hosts. After each reboot, the first SSH or git command asks for the passphrase once.

API keys stay in 1Password and load at runtime, for example:

```bash
op run --env-file=.env.op -- your-command
```

## Update

```bash
up
```

This pulls dotfiles, then upgrades OS packages, mise tools and Neovim plugins.

## Change something

| To change | Edit |
|---|---|
| CLI tools and runtimes | `home/dot_config/mise/config.toml` |
| GUI apps and OS packages | `home/.chezmoidata/packages.yaml` |
| macOS settings | `home/.chezmoiscripts/darwin/` |
| Fedora settings | `home/.chezmoiscripts/fedora/` |

Then run `chezmoi apply`. VS Code settings use its built-in Settings Sync.

## Window management

On the Mac, Rectangle Pro handles window snapping with its default shortcuts. Fedora runs KDE Plasma with its own defaults, except for the bottom panel: full width, 36px tall, always visible, with only Ghostty and Chrome pinned.

## Keyboard shortcuts

On Fedora, [Toshy](https://github.com/RedBearAK/toshy) makes shortcuts match the Mac: `Cmd+C`, `Cmd+Q`, `Option+←` and so on. It relies on apps keeping their default shortcuts, so don't rebind them. Its installer asks questions, so `chezmoi apply` only runs it from a terminal inside Plasma.

Toshy is pinned to a commit in `home/.chezmoiexternal.toml.tmpl`. To upgrade, change the commit, run `chezmoi apply`, then `~/.local/share/toshy/setup_toshy.py install`.

## Rex

Fedora runs a personal [Rex](https://www.superlogical.com/rex/docs) server that starts at boot and keeps sessions alive after logout. `chezmoi apply` installs it from Rex's preview channel and sets up its skill for Claude Code and Codex. The server joins the tailnet as its own device, `rex`, so Rex for Mac connects to `https://rex.<tailnet>.ts.net`.

## License

MIT
