# dotfiles

My personal macOS development environment. This is a step-by-step guide to reproducing it from scratch on a new Mac, in the order I'd actually follow it.

> **Status:** Manual guide (first pass). A bootstrap script is planned for the next pass.

---

## What a new terminal tab looks like

When you open a new tab in Ghostty, this is what fires in order and what produces each visual element:

1. **Ghostty** renders the window — block cursor (no blink), Catppuccin Mocha colour scheme, JetBrainsMono Nerd Font at 14px, 8px horizontal / 6px vertical padding, and a native macOS tabs-style titlebar.

2. **`.zshrc` runs** — tmux auto-starts immediately (before anything else, so it has raw terminal access). Each new tab creates a fresh numbered session (0, 1, 2 …).

3. **Inside tmux** — the Catppuccin Mocha status bar appears at the bottom of the window showing: current application · session number · working directory · date and time.

4. **Powerlevel10k renders** the two-line prompt:
   ```
   ╭─  ~/path/to/dir  on  branch [+1 !2]
   ╰─ ➜
   ```
   Left side: directory and git status. Right side: Node version (when in a project), AWS profile (when running aws commands), current time.

5. **zsh-autosuggestions** shows ghost text in grey as you type, based on your command history. Accept with `Ctrl+F`.

6. **zsh-syntax-highlighting** colours commands as you type — green for valid commands, red for unrecognised ones.

The Catppuccin Mocha theme runs consistently across all four layers: Ghostty window, tmux status bar, Powerlevel10k prompt, and Neovim.

---

## How to use these dotfiles

There are two approaches. **Symlinks are recommended** — they keep the files in sync so edits to `~/.zshrc` go straight back into the repo.

### Option A — Symlinks (recommended)

Run from the root of this cloned repo:

```sh
DOTFILES="$(pwd)"

ln -sf "$DOTFILES/zsh/.zshrc"      ~/.zshrc
ln -sf "$DOTFILES/zsh/.zprofile"   ~/.zprofile
ln -sf "$DOTFILES/p10k/.p10k.zsh"  ~/.p10k.zsh
ln -sf "$DOTFILES/tmux/.tmux.conf" ~/.tmux.conf
ln -sf "$DOTFILES/git/.gitconfig"  ~/.gitconfig
ln -sf "$DOTFILES/npm/.npmrc"      ~/.npmrc

mkdir -p ~/.config/ghostty && ln -sf "$DOTFILES/ghostty/config" ~/.config/ghostty/config
mkdir -p ~/.config/nvim    && ln -sf "$DOTFILES/nvim/init.lua"  ~/.config/nvim/init.lua
```

To verify a symlink is wired up correctly:

```sh
ls -la ~/.zshrc
# ~/.zshrc -> /Users/you/dotfiles/zsh/.zshrc
```

With symlinks in place, editing `~/.zshrc` edits the file in this repo directly. `git diff` will show your changes.

### Option B — Copy (simpler, no sync)

```sh
cp zsh/.zshrc ~/.zshrc
cp zsh/.zprofile ~/.zprofile
cp p10k/.p10k.zsh ~/.p10k.zsh
cp tmux/.tmux.conf ~/.tmux.conf
cp git/.gitconfig ~/.gitconfig
cp npm/.npmrc ~/.npmrc
mkdir -p ~/.config/ghostty && cp ghostty/config ~/.config/ghostty/config
mkdir -p ~/.config/nvim    && cp nvim/init.lua  ~/.config/nvim/init.lua
```

With copy, you need to re-run these commands whenever you pull updates from the repo, or manually copy back any edits you make to the live files.

---

## Contents

1. [System Preferences](#1-system-preferences)
2. [Xcode Command Line Tools](#2-xcode-command-line-tools)
3. [Homebrew](#3-homebrew)
4. [Core CLI Tools](#4-core-cli-tools)
5. [Fonts](#5-fonts)
6. [Ghostty](#6-ghostty)
7. [Shell — zsh + Powerlevel10k](#7-shell--zsh--powerlevel10k)
8. [tmux](#8-tmux)
9. [Git & GitHub](#9-git--github)
10. [Node.js via nvm](#10-nodejs-via-nvm)
11. [Neovim](#11-neovim)
12. [Dotfiles reference](#12-dotfiles-reference)
13. [macOS Apps](#13-macos-apps)

---

## 1. System Preferences

A few quick defaults before anything else.

```sh
# Dock — set tile size to 42
defaults write com.apple.dock tilesize -integer 42
killall Dock
```

---

## 2. Xcode Command Line Tools

Required before Homebrew and most other tools.

```sh
xcode-select --install
```

Follow the prompt to install. This takes a few minutes.

---

## 3. Homebrew

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

After install, Homebrew will print a "Next steps" block. Run the two `eval` and `echo` commands it gives you — they add Homebrew to your `PATH` in `~/.zprofile`. The `.zprofile` in this repo already contains:

```sh
eval "$(/opt/homebrew/bin/brew shellenv)"
```

---

## 4. Core CLI Tools

### Formulae

```sh
brew install \
  git \
  gh \
  git-lfs \
  eza \
  bat \
  tree \
  neovim \
  vim \
  pnpm \
  supabase \
  zsh-autosuggestions \
  zsh-completions \
  zsh-syntax-highlighting \
  powerlevel10k \
  tmux
```

### Casks

```sh
brew install --cask \
  font-jetbrains-mono-nerd-font \
  bruno
```

---

## 5. Fonts

The font is installed via the cask above. JetBrainsMono Nerd Font is used in both Ghostty and Neovim.

---

## 6. Ghostty

Download from [ghostty.org](https://ghostty.org) or via Homebrew Cask:

```sh
brew install --cask ghostty
```

Copy (or symlink) the config file:

```sh
mkdir -p ~/.config/ghostty
cp ghostty/config ~/.config/ghostty/config
```

**What the config sets:**

| Setting | Value | Effect |
|---|---|---|
| `theme` | Catppuccin Mocha | Dark background, muted pastels — matches tmux and Neovim |
| `font-family` | JetBrainsMono Nerd Font | Enables all Nerd Font icons in the prompt and status bar |
| `font-size` | 14 | |
| `cursor-style` | block | Solid block cursor |
| `cursor-style-blink` | false | Cursor stays solid, no animation |
| `window-padding-x/y` | 8 / 6 | Breathing room around the terminal content |
| `window-padding-balance` | true | Padding distributes evenly on all sides |
| `macos-titlebar-style` | tabs | Native macOS tab bar across the top of the window |

---

## 7. Shell — zsh + Powerlevel10k

### Shell plugins

Already installed via `brew install` above. Copy `.zshrc` and `.zprofile` from this repo to `~/`:

```sh
cp zsh/.zshrc ~/.zshrc
cp zsh/.zprofile ~/.zprofile
```

### Powerlevel10k config

The `.p10k.zsh` file contains the full prompt configuration. Copy it to `~/`:

```sh
cp p10k/.p10k.zsh ~/.p10k.zsh
```

To re-run the interactive configurator at any time:

```sh
p10k configure
```

### Prompt layout

The Powerlevel10k config (`p10k/.p10k.zsh`) produces a two-line prompt:

```
╭─  ~/path/to/dir  on  branch [+1 !2]          via  v22.15.0   14:32
╰─ ➜
```

- `╭─` / `╰─` — multiline connectors drawn with Unicode box characters
- Left line 1: current directory (truncated to 3 levels), git branch and status
- Right line 1: Node.js version (shows only when `package.json` is present), AWS profile (shows only when running `aws`/`terraform`), current time
- Left line 2: `➜` prompt symbol — green on success, red on error

### Autosuggestions and syntax highlighting

- **Autosuggestions**: ghost text appears in grey (`fg=8`) as you type, pulled from history. Accept the full suggestion with `Ctrl+F`.
- **Syntax highlighting**: commands turn green when recognised, red when not — feedback before you hit Enter.

### Note on tmux + new terminal tabs

The `.zshrc` auto-starts tmux with no session name, so each new Ghostty tab always gets a fresh, auto-numbered tmux session (0, 1, 2 …). Run `tmux ls` to see all open sessions and `tmux attach -t <n>` to reattach to one.

---

## 8. tmux

### TPM (plugin manager)

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Copy `.tmux.conf` to `~/`:

```sh
cp tmux/.tmux.conf ~/.tmux.conf
```

### Install plugins

Open a tmux session and press `prefix + I` (capital i) to install plugins. Default prefix is `Ctrl-b`.

The config uses:
- `tmux-plugins/tpm` — plugin manager
- `catppuccin/tmux` — Catppuccin Mocha status bar

### Status bar

The Catppuccin Mocha status bar sits at the bottom of the window and shows four segments on the right:

```
[current app]  [session number]  [~/working/dir]  [Sat 07 Jun  14:32]
```

It refreshes every 5 seconds. The left side is empty — the prompt itself carries all the context you need.

### Terminal compatibility settings

The config includes three settings that are required for Claude Code and other tools that use advanced terminal input (bracketed paste, extended key sequences, etc.):

```
set -g allow-passthrough on      # lets tools send terminal escape sequences through tmux
set -s extended-keys on          # enables extended key reporting
set -as terminal-features 'xterm*:extkeys'  # advertises extended key support to applications
```

Without these, some keyboard shortcuts and UI features in Claude Code and similar tools will not work correctly inside tmux.

### Scrolling

Mouse scrolling is enabled (`set -g mouse on`). Just use the trackpad or mouse wheel inside any pane.

Keyboard: `prefix + [` enters copy mode — use arrow keys, Page Up/Down, or `u`/`d` to scroll half-page. Press `q` to exit.

---

## 9. Git & GitHub

### Git config

Edit `git/.gitconfig` with your name and email, then copy it to `~/`:

```sh
cp git/.gitconfig ~/.gitconfig
git lfs install
```

### SSH key for GitHub

```sh
# Generate key
ssh-keygen -t ed25519 -C "your@email.com"

# Add to agent (macOS Keychain)
eval "$(ssh-agent -s)"
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

Add an entry to `~/.ssh/config`:

```
Host github.com
  HostName github.com
  User git
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
```

### GitHub CLI auth

```sh
gh auth login
```

Follow the prompts — choose GitHub.com, SSH, and paste or upload your public key.

---

## 10. Node.js via nvm

### Install nvm

```sh
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
```

The `.zprofile` already sources nvm:

```sh
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
```

### Install Node

```sh
nvm install 22
nvm alias default 22
```

---

## 11. Neovim

Config lives at `~/.config/nvim/init.lua`. Copy it from this repo:

```sh
mkdir -p ~/.config/nvim
cp nvim/init.lua ~/.config/nvim/init.lua
```

The `init.lua` in this repo includes the lazy.nvim bootstrap block — it will clone and install itself on first launch. Just open Neovim:

```sh
nvim
```

**Plugins configured:**
- `catppuccin/nvim` — Catppuccin Mocha colorscheme

**Key settings:**
- Relative line numbers
- 2-space indent, expandtab
- Leader key: `Space`
- Split right/below

---

## 12. Dotfiles reference

All config files and their destinations. See [How to use these dotfiles](#how-to-use-these-dotfiles) at the top for the symlink and copy commands.

| File in repo | Destination | What it configures |
|---|---|---|
| `zsh/.zshrc` | `~/.zshrc` | Shell aliases, history, completions, tmux auto-start, plugins |
| `zsh/.zprofile` | `~/.zprofile` | Homebrew PATH, NVM init (runs once at login) |
| `p10k/.p10k.zsh` | `~/.p10k.zsh` | Powerlevel10k prompt layout and colours |
| `tmux/.tmux.conf` | `~/.tmux.conf` | Status bar, mouse scrolling, terminal compatibility |
| `git/.gitconfig` | `~/.gitconfig` | Name, email, default branch, Git LFS |
| `ghostty/config` | `~/.config/ghostty/config` | Theme, font, cursor, padding, titlebar style |
| `nvim/init.lua` | `~/.config/nvim/init.lua` | Neovim options, lazy.nvim bootstrap, Catppuccin theme |
| `npm/.npmrc` | `~/.npmrc` | npm defaults (no auth tokens) |

---

## 13. macOS Apps

Most apps are available via Homebrew Cask. Install in one go:

```sh
brew install --cask \
  ghostty \
  visual-studio-code \
  cursor \
  claude \
  github \
  docker \
  figma \
  1password \
  rectangle \
  caffeine \
  notion \
  slack \
  google-chrome \
  spotify \
  whatsapp \
  bruno \
  insomnia \
  copyclip
```

### Login Items

After install, add to Login Items (System Settings > General > Login Items):

- **Rectangle** — window management
- **Caffeine** — prevent sleep
- **Notion** — auto-open on login

### Codex

Install from the OpenAI website directly.

### Kiro

Install from the AWS Kiro website directly.

---

## AWS CLI (optional, project-specific)

```sh
# Download and install from https://aws.amazon.com/cli/
# Then configure a named profile:
aws configure --profile <your-profile-name>
```

Add to `.zshrc` for your project:

```sh
export AWS_PROFILE=<your-profile-name>
export CDK_DEFAULT_ACCOUNT=<your-account-id>
```

---

## What's next

- [ ] `bootstrap.sh` — a single script to automate most of this
- [ ] `Brewfile` — declarative list of all brew installs for `brew bundle`
- [ ] Symlink strategy — use stow or a simple symlink script instead of copying files
