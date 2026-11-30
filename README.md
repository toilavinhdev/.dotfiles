# Dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Prerequisites

```bash
# Ubuntu/Debian
sudo apt install stow zsh tmux git neovim ripgrep -y

# Fedora
sudo dnf install stow zsh tmux git neovim ripgrep -y
```

A [Nerd Font](https://www.nerdfonts.com/) is required for the tmux and
Neovim statusline icons (JetBrainsMono is bundled in `.fonts/`).

[Pi](https://pi.dev) (coding agent) is installed separately, see
[pi/README.md](pi/README.md).

## Structure

```
.
├── git/.config/git/config              # Git config and aliases
├── lazydocker/.config/lazydocker/      # Lazydocker config
├── nvim/
│   ├── .config/nvim/init.lua           # Neovim config (lazy.nvim plugins)
│   └── .config/nvim/lazy-lock.json     # Pinned plugin versions
├── omp/.omp/agent/                     # oh-my-pi settings, approval policy, tmux notification
├── pi/.pi/agent/                       # Pi agent settings + extensions (see pi/README.md)
├── tmux/.config/tmux/tmux.conf         # Tmux config (TPM plugins, agent status colours)
├── vscode/
│   ├── .config/Code/User/settings.json # VS Code settings
│   └── extensions/                     # Extension import/export scripts
├── zsh/                                # Zsh config (see zsh/README.md)
└── .fonts/                             # JetBrainsMono Nerd Font (not stowed)
```

Each top-level directory is a stow package. Its contents mirror `$HOME`, so
`git/.config/git/config` is linked to `~/.config/git/config`.

## Usage

```bash
# Symlink all packages
stow -v */

# Symlink a specific package
stow -v zsh

# Remove symlinks
stow -D zsh

# Re-link after adding files
stow -v -R zsh
```

`.fonts/` is kept in the repo for reference but is not a stow package.

## Packages

| Package | Description |
|---------|-------------|
| `git` | Git config with sane defaults and aliases |
| `lazydocker` | Lazydocker TUI config |
| `nvim` | Neovim config: lazy.nvim, catppuccin, treesitter, telescope, nvim-tree |
| `omp` | Oh My Pi: model roles, approval mode and bash command rules, tmux window badges |
| `pi` | Pi coding agent: settings, bash approval guard, tmux notifications (see [pi/README.md](pi/README.md)) |
| `tmux` | Tmux config with TPM, resurrect, a custom status bar and agent status colours |
| `vscode` | VS Code settings and extension scripts |
| `zsh` | Zsh, Oh My Zsh and custom theme/functions (see [zsh/README.md](zsh/README.md)) |

## Conventions

- One directory per tool/package
- Use `.config/` for XDG-compliant tools
- Keep configs minimal and portable
- Commit one package per commit using `type(scope): subject`
- Test before committing
