---
name: stow-dotfiles
description: "Install, bootstrap, or repair the user's GNU Stow dotfiles repo at ~/.dotfiles (packages: git, lazydocker, nvim, pi, tmux, vscode, zsh, plus bundled fonts). Use this skill whenever the user wants to set these dotfiles up on a new machine (Linux, WSL, or macOS), stow/re-stow/remove a package, add a new package, fix stow conflicts, or handle the special packages that need extra steps first — especially zsh/Oh My Zsh (install Oh My Zsh BEFORE stowing the zsh package so the custom theme has a home), tmux/TPM plugins, Neovim lazy.nvim + Mason LSP servers, Pi extensions, and VS Code extension import/export. Trigger even if the user just says \"cài dotfiles\", \"setup máy mới\", \"stow lại\", \"sửa stow\", or \"cài theme zsh\"."
---

# stow-dotfiles

Bootstrap and maintain the user's dotfiles repo. Every top-level directory is a
GNU Stow package whose contents mirror `$HOME`, so `nvim/.config/nvim/init.lua`
becomes `~/.config/nvim/init.lua`.

Repo path: `~/.dotfiles` (adjust if it is cloned elsewhere). Run stow from the
repo root.

This skill itself lives at `.agents/skills/stow-dotfiles/` at the repo root (a
project-local Agent Skill, discovered when Pi runs from inside the repo). It is
**not** a stow package and is never linked into `$HOME`.

## Packages

| Package | What it links | Notes |
|---------|---------------|-------|
| `git` | `~/.config/git/config`, `~/.config/git/hooks/pre-commit` | `core.hooksPath` points at the hooks dir; keep the hook executable |
| `lazydocker` | `~/.config/lazydocker/config.yml` | needs the `lazydocker` binary |
| `nvim` | `~/.config/nvim/{init.lua,lazy-lock.json}` | lazy.nvim bootstraps on first launch |
| `pi` | `~/.pi/agent/extensions/**` | runtime files (settings/auth/sessions) are **not** in the repo |
| `tmux` | `~/.config/tmux/{tmux.conf,scripts/popup.sh}` | TPM auto-clones on start; then press `prefix + I` |
| `vscode` | `~/.config/Code/User/settings.json` | `vscode/extensions/` is **not** stowed (helper scripts) |
| `zsh` | `~/.zshenv`, `~/.config/zsh/**`, `~/.config/.oh-my-zsh/themes/*` | **Oh My Zsh must exist first** (see below) |
| `.fonts/` | nothing | bundled JetBrainsMono Nerd Font, **not** a stow package |

## Prerequisites

```bash
# Ubuntu/Debian
sudo apt install stow zsh tmux git neovim ripgrep -y
# Fedora
sudo dnf install stow zsh tmux git neovim ripgrep -y
```

Also needed: a Nerd Font (for tmux/nvim icons), and for Neovim a C compiler
(`build-essential`) plus `node` for some tree-sitter parsers. C# LSP needs the
.NET SDK (`dotnet`). Optional: `lazygit`, `lazydocker`, `fzf`, `curl`, `lsof`,
archive tools (`unzip`, `unrar`, `p7zip`) for the zsh helper functions.

## Install order (important)

Do these in order; the order prevents stow/oh-my-zsh and plugin-manager conflicts.

### 1. Fonts (optional but recommended)

`.fonts/` is not stowed. Install it manually:

```bash
mkdir -p ~/.local/share/fonts
cp ~/.dotfiles/.fonts/JetBrainsMono/*.ttf ~/.local/share/fonts/
fc-cache -fv
```

On WSL with Windows Terminal, also install the `.ttf` files on the Windows side —
a font installed inside WSL is not visible to the Windows terminal.

### 2. zsh + Oh My Zsh FIRST, then stow zsh  (special case)

The zsh package ships a custom theme at
`zsh/.config/.oh-my-zsh/themes/toilavinhdev.zsh-theme`. If you stow `zsh` before
Oh My Zsh exists, stow creates `~/.config/.oh-my-zsh/` and the Oh My Zsh
installer then refuses to clone into the non-empty directory. So:

```bash
# shell + default login shell
sudo apt install zsh -y
chsh -s "$(command -v zsh)"          # log out/in to take effect

# install Oh My Zsh into the path the config expects ($ZSH)
ZSH="$HOME/.config/.oh-my-zsh" sh -c "$(curl -fsSL https://install.ohmyz.sh/)"

# plugins the config loads
git clone https://github.com/zsh-users/zsh-autosuggestions \
  "$HOME/.config/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
git clone https://github.com/zsh-users/zsh-syntax-highlighting \
  "$HOME/.config/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"

# now link the theme/config
cd ~/.dotfiles && stow -v zsh
```

`~/.zshenv` sets `ZDOTDIR=~/.config/zsh`, so the rest of the zsh files load from
there. Optional login-shell config: copy `zsh/.config/zsh/.zprofile.example` to
`zsh/.config/zsh/.zprofile` in the repo. Reload with `source ~/.zshenv` or the
`reload` alias.

### 3. Stow the remaining packages

```bash
cd ~/.dotfiles
stow -n -v git lazydocker nvim pi tmux vscode   # dry run first
stow -v -R git lazydocker nvim pi tmux vscode
```

Do **not** use `stow -v */` for a fresh machine: it includes `zsh` (see step 2)
and stow requires explicit package names when ordering matters.

### 4. Post-install steps

- **tmux:** start `tmux`; `tmux.conf` clones TPM to `~/.config/tmux/plugins/tpm`
  on first load. Then press `prefix + I` to install plugins (`tmux-sensible`).
  `prefix + e` opens the popup menu (needs `lazygit`/`lazydocker`).
- **nvim:** open `nvim` once. lazy.nvim installs the plugins, Mason installs
  `csharp_ls` + `csharpier`, tree-sitter builds parsers. Pinned versions are in
  `lazy-lock.json`; restore with `:Lazy restore` if plugins drifted.
- **pi:** install Pi (`curl -fsSL https://pi.dev/install.sh | sh`, Node >= 22.19),
  then `stow -v -R pi` and run `/reload` inside Pi. `tmux-notify` plays
  `tmux-notify/sounds/dingdong.wav`; it needs a player — `ffplay` works on WSLg,
  install `pulseaudio-utils` if you prefer `paplay`. `bash-guard` rules live in
  `bash-guard/rules.json`.
- **vscode:** import extensions from the repo (not stowed):
  `~/.dotfiles/vscode/extensions/import-extensions.sh` (or the `.ps1` on Windows).
  Requires the `code` CLI.

## Stow cheatsheet

```bash
cd ~/.dotfiles
stow -n -v PKG        # dry run: show what would change
stow -v PKG           # link a package
stow -v -R PKG        # re-link after adding/removing files
stow -D PKG           # remove a package's symlinks
stow -v -R */         # re-link everything (only safe once zsh is set up)
```

## Gotchas

- **`.stow-local-ignore` lives inside a package dir**, not at the repo root.
  Stow reads `<package>/.stow-local-ignore` and matches patterns relative to the
  package. Example: `vscode/.stow-local-ignore` contains `extensions` so the
  helper scripts stay in the repo instead of linking `~/extensions`.
- **README files in packages are auto-ignored** by stow's default ignore list
  (`^/README.*`), so `pi/README.md` / `zsh/README.md` do not leak into `$HOME`.
- **Never edit files under `~/.config/nvim`, `~/.pi/agent`, or `~/.config/zsh`
  directly** — they are symlinks. Edit `~/.dotfiles/...` instead.
- **`~/.pi/agent` mixes symlinks with runtime files** (`auth.json`,
  `models-store.json`, `sessions/`). Stow links individual entries; do not fold
  the whole directory.
- **Stow refuses to overwrite real files.** If a target exists and is not a
  symlink, back it up first (the zsh `fbak` helper does timestamped backups) or
  move it away, then re-run stow.
- **Adding a new package:** create `newpkg/.config/...` (mirroring `$HOME`), add
  a package-local `.stow-local-ignore` if needed, then `stow -v newpkg` and add
  a row to the repo README table.
- **Git hook:** `git` package installs a global pre-commit secret guard via
  `core.hooksPath`. It asks on a TTY, blocks when non-interactive; bypass with
  `ALLOW_SECRET_COMMIT=1 git commit ...`.
- **WSL audio:** WSLg only ships `ffplay`; `paplay`/`aplay` are absent by default.

## Verify

```bash
cd ~/.dotfiles
stow -n -v */                                       # expect links, no conflicts
readlink ~/.config/nvim ~/.config/tmux ~/.zshenv    # point back into ~/.dotfiles
git config --get core.hooksPath                     # ~/.config/git/hooks
nvim --headless '+checkhealth vim.lsp' +qa          # LSP health
```

## Conventions

- One top-level directory per tool/package; use `.config/` for XDG tools.
- Commit one package per commit with `type(scope): subject` (e.g.
  `refactor(nvim): ...`, `chore(pi): ...`).
- Keep configs minimal and portable.
