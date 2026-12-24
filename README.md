# dotfiles

Personal setup for a MacBook, managed with [chezmoi](https://www.chezmoi.io/). Built for instant software engineering and AI coding agent workflows using fish, Ghostty, Neovim (LazyVim), mise, and TokyoNight Night.

## Install

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply zouhir
```

This installs Homebrew (only for `fish`, `git`, `tmux`, and macOS GUI apps), `mise` (for all CLI tools and language runtimes), shell configs (including `~/.zshenv` so AI coding agents find every tool in non-interactive `zsh`), and macOS defaults.

## After sign-in

These steps run once on a new Mac:

1. Open **1Password**, sign in, and enable **Settings → Developer → Integrate with 1Password CLI** and **SSH agent**.
   *(1Password's SSH agent is scoped strictly to `*-prod` servers in `~/.ssh/config`. GitHub and Git commit signing use the local `~/.ssh/id_ed25519` key cloned once by `setup-auth`, so coding agents never hit 1Password prompts.)*
2. Pull your shared SSH key & host config and authenticate `gh`:

   ```fish
   setup-auth
   ```

3. Verify the machine and non-interactive agent environment:

   ```fish
   doctor
   ```

4. Open **OrbStack** once to start the container daemon, and create nine desktops in Mission Control so `Ctrl+1–9` works.

## Daily commands

| Command | What it does |
|---|---|
| `setup-auth` | Pulls your shared SSH key (`~/.ssh/id_ed25519`) and `~/.ssh/config.local` from 1Password once, adds the key to Apple Keychain, and checks `gh` + GitHub SSH |
| `doctor` | Verifies agent `zsh` `PATH`, 1Password-free Git/SSH, `gh`, OrbStack, and `chezmoi` status |
| `up` | Pulls dotfiles, then upgrades Homebrew packages, `mise` tools, and Neovim plugins |

## Change something

| To change | Edit |
|---|---|
| CLI tools and runtimes | `home/dot_config/mise/config.toml` |
| GUI apps and OS packages | `home/.chezmoidata/packages.yaml` |
| macOS settings | `home/.chezmoiscripts/darwin/` |

Then run `chezmoi apply`. VS Code settings use its built-in Settings Sync.

## Window management

Rectangle Pro handles window snapping with its default shortcuts.

## License

MIT
