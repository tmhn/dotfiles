# dotfiles

My macOS development environment. Follow these steps in order on a new Mac.

> **One-liner for a fresh Mac:**
> ```sh
> curl -fsSL https://raw.githubusercontent.com/tmhn/dotfiles/main/bootstrap.sh | bash
> ```
> Or run `bootstrap.sh` directly if you've already cloned the repo.

---

## Contents

1. [Xcode Command Line Tools](#1-xcode-command-line-tools)
2. [Homebrew + tools](#2-homebrew--tools)
3. [Clone this repo](#3-clone-this-repo)
4. [Apply dotfiles](#4-apply-dotfiles)
5. [Ghostty](#5-ghostty)
6. [tmux plugins](#6-tmux-plugins)
7. [Git & GitHub](#7-git--github)
8. [Node.js](#8-nodejs)
9. [Neovim](#9-neovim)
10. [macOS apps](#10-macos-apps)
11. [System preferences](#11-system-preferences)

---

## 1. Xcode Command Line Tools

Required by Homebrew and Git.

```sh
xcode-select --install
```

Follow the prompt. Takes a few minutes.

---

## 2. Homebrew + tools

Install Homebrew:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

After it finishes, run the two commands Homebrew prints under "Next steps" to add it to your PATH. Then install everything:

```sh
brew install \
  git gh git-lfs \
  eza bat tree \
  neovim vim \
  pnpm supabase \
  zsh-autosuggestions zsh-completions zsh-syntax-highlighting \
  powerlevel10k \
  tmux

brew install --cask font-jetbrains-mono-nerd-font bruno
```

---

## 3. Clone this repo

```sh
git clone git@github.com:tmhn/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

---

## 4. Apply dotfiles

This symlinks every config file to its correct location. After this, editing a file anywhere (e.g. `~/.zshrc`) edits the repo file directly.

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

Open a new terminal tab to pick up the new shell config.

> **First-time only:** edit `git/.gitconfig` and replace `Your Name` and `your@email.com` before symlinking.

---

## 5. Ghostty

Download from [ghostty.org](https://ghostty.org) or:

```sh
brew install --cask ghostty
```

The config is already symlinked from step 4. Ghostty will pick it up on next launch.

**What the config sets:**
- Theme: Catppuccin Mocha
- Font: JetBrainsMono Nerd Font, 14px
- Cursor: solid block, no blink
- Titlebar: macOS tabs style
- Padding: 8px horizontal, 6px vertical

---

## 6. tmux plugins

Install TPM (the tmux plugin manager):

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Open a tmux session, then press `Ctrl-b` then `I` (capital i) to install plugins. This installs the Catppuccin Mocha status bar.

**Scrolling inside tmux:**
- Trackpad / mouse wheel works out of the box (`mouse on` is set)
- Keyboard: `Ctrl-b [` to enter scroll mode, arrow keys or Page Up/Down to scroll, `q` to exit

---

## 7. Git & GitHub

Enable Git LFS:

```sh
git lfs install
```

Generate an SSH key and add it to GitHub:

```sh
ssh-keygen -t ed25519 -C "your@email.com"
eval "$(ssh-agent -s)"
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
gh auth login
```

When prompted by `gh auth login`: choose **GitHub.com → SSH → upload your key**.

---

## 8. Node.js

Install nvm:

```sh
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
```

Open a new terminal tab, then install Node:

```sh
nvm install 22
nvm alias default 22
```

---

## 9. Neovim

The config is already symlinked from step 4. Open Neovim and it will bootstrap itself:

```sh
nvim
```

[lazy.nvim](https://github.com/folke/lazy.nvim) installs on first launch — no manual steps needed.

---

## 10. macOS apps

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

Also install manually from their websites:
- **Codex** — OpenAI
- **Kiro** — AWS

**Add to Login Items** (System Settings → General → Login Items):
- Rectangle
- Caffeine
- Notion

---

## 11. System preferences

```sh
# Dock tile size
defaults write com.apple.dock tilesize -integer 42 && killall Dock
```

---

## Reference

### What opens when you start a new tab

1. **Ghostty** — block cursor, Catppuccin Mocha theme, JetBrainsMono Nerd Font
2. **tmux** — auto-starts via `.zshrc`; each tab gets a fresh numbered session
3. **Status bar** — Catppuccin Mocha bar at the bottom: app · session · directory · time
4. **Prompt** — two-line Powerlevel10k:
   ```
   ╭─  ~/path/to/dir  on  main [!2]           v22.15.0   14:32
   ╰─ ➜
   ```
5. **Ghost text** — autosuggestions in grey as you type; accept with `Ctrl-F`
6. **Syntax colour** — commands go green (valid) or red (unrecognised) as you type

The Catppuccin Mocha theme runs across all layers: Ghostty, tmux, the prompt, and Neovim.

### Config file map

| File in repo | Symlinked to | What it controls |
|---|---|---|
| `zsh/.zshrc` | `~/.zshrc` | Aliases, history, completions, tmux auto-start |
| `zsh/.zprofile` | `~/.zprofile` | Homebrew PATH, nvm init |
| `p10k/.p10k.zsh` | `~/.p10k.zsh` | Prompt layout and colours |
| `tmux/.tmux.conf` | `~/.tmux.conf` | Status bar, mouse scroll, terminal compatibility |
| `git/.gitconfig` | `~/.gitconfig` | Name, email, default branch, Git LFS |
| `ghostty/config` | `~/.config/ghostty/config` | Theme, font, cursor, padding |
| `nvim/init.lua` | `~/.config/nvim/init.lua` | Editor settings, plugins, Catppuccin theme |
| `npm/.npmrc` | `~/.npmrc` | npm defaults |

### AWS (project-specific)

Download the CLI from [aws.amazon.com/cli](https://aws.amazon.com/cli), then:

```sh
aws configure --profile <your-profile-name>
```

Add to the bottom of `zsh/.zshrc` for each project:

```sh
export AWS_PROFILE=<your-profile-name>
export CDK_DEFAULT_ACCOUNT=<your-account-id>
```

---

## What's next

- [x] `bootstrap.sh` — single script to automate steps 1–11
- [ ] `Brewfile` — declarative brew bundle for reproducible installs
