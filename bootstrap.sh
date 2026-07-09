#!/usr/bin/env bash
# bootstrap.sh — new Mac setup
# Usage: bash bootstrap.sh
# Or on a fresh Mac: curl -fsSL https://raw.githubusercontent.com/tmhn/dotfiles/main/bootstrap.sh | bash

set -euo pipefail

# ─── helpers ──────────────────────────────────────────────────────────────────

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
RESET='\033[0m'

step()    { echo -e "\n${BLUE}${BOLD}▶  $*${RESET}"; }
ok()      { echo -e "   ${GREEN}✓  $*${RESET}"; }
info()    { echo -e "   ${YELLOW}→  $*${RESET}"; }
note()    { echo -e "   ${YELLOW}!  $*${RESET}"; }
pause()   { echo -e "\n${YELLOW}${BOLD}[ACTION]${RESET} $*\n   Press Enter when done…"; read -r _; }

DOTFILES="$HOME/dotfiles"
REPO="https://github.com/tmhn/dotfiles.git"

# ─── 1. Xcode Command Line Tools ──────────────────────────────────────────────

step "1 / 11  Xcode Command Line Tools"
if xcode-select -p &>/dev/null; then
  ok "Already installed"
else
  info "Triggering install dialog…"
  xcode-select --install 2>/dev/null || true
  pause "Accept the Xcode Command Line Tools install dialog and wait for it to finish."
fi

# ─── 2. Homebrew ──────────────────────────────────────────────────────────────

step "2 / 11  Homebrew"
if command -v brew &>/dev/null; then
  ok "Already installed"
else
  info "Installing Homebrew…"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  ok "Installed"
fi

# Add Homebrew to PATH for this session (handles both Apple Silicon and Intel).
if [[ -f /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# ─── 3. CLI tools ─────────────────────────────────────────────────────────────

step "3 / 11  CLI tools"
brew install \
  git gh git-lfs \
  eza bat tree \
  neovim vim \
  pnpm supabase \
  zsh-autosuggestions zsh-completions zsh-syntax-highlighting \
  powerlevel10k \
  tmux
brew install --cask font-jetbrains-mono-nerd-font
ok "All CLI tools installed"

# ─── 4. Clone dotfiles ────────────────────────────────────────────────────────

step "4 / 11  Clone dotfiles"
if [[ -d "$DOTFILES/.git" ]]; then
  ok "Already cloned — pulling latest"
  git -C "$DOTFILES" pull --ff-only
else
  info "Cloning $REPO → $DOTFILES"
  git clone "$REPO" "$DOTFILES"
  ok "Cloned"
fi

# ─── 5. Git identity ──────────────────────────────────────────────────────────

step "5 / 11  Git identity"
GITCONFIG="$DOTFILES/git/.gitconfig"
CURRENT_NAME=$(git config -f "$GITCONFIG" user.name 2>/dev/null || echo "")
CURRENT_EMAIL=$(git config -f "$GITCONFIG" user.email 2>/dev/null || echo "")

if [[ "$CURRENT_NAME" == "Your Name" || -z "$CURRENT_NAME" ]]; then
  echo -n "   Full name for Git commits: "
  read -r GIT_NAME
  git config -f "$GITCONFIG" user.name "$GIT_NAME"
fi

if [[ "$CURRENT_EMAIL" == "your@email.com" || -z "$CURRENT_EMAIL" ]]; then
  echo -n "   Email for Git commits: "
  read -r GIT_EMAIL
  git config -f "$GITCONFIG" user.email "$GIT_EMAIL"
fi
ok "Git identity saved to $GITCONFIG"

# ─── 6. Symlink dotfiles ──────────────────────────────────────────────────────

step "6 / 11  Symlinking config files"
ln -sf "$DOTFILES/zsh/.zshrc"      "$HOME/.zshrc"
ln -sf "$DOTFILES/zsh/.zprofile"   "$HOME/.zprofile"
ln -sf "$DOTFILES/p10k/.p10k.zsh"  "$HOME/.p10k.zsh"
ln -sf "$DOTFILES/tmux/.tmux.conf" "$HOME/.tmux.conf"
ln -sf "$DOTFILES/git/.gitconfig"  "$HOME/.gitconfig"
ln -sf "$DOTFILES/npm/.npmrc"      "$HOME/.npmrc"
mkdir -p "$HOME/.config/ghostty" && ln -sf "$DOTFILES/ghostty/config" "$HOME/.config/ghostty/config"
mkdir -p "$HOME/.config/nvim"    && ln -sf "$DOTFILES/nvim/init.lua"  "$HOME/.config/nvim/init.lua"
ok "All dotfiles symlinked"

# ─── 7. tmux Plugin Manager ───────────────────────────────────────────────────

step "7 / 11  tmux Plugin Manager (TPM)"
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [[ -d "$TPM_DIR" ]]; then
  ok "TPM already installed"
else
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
  ok "TPM cloned to $TPM_DIR"
fi
note "Reminder: after this script, open tmux and press Ctrl-b then I to install plugins."

# ─── 8. SSH key + GitHub ──────────────────────────────────────────────────────

step "8 / 11  SSH key + GitHub CLI"
SSH_KEY="$HOME/.ssh/id_ed25519"
if [[ -f "$SSH_KEY" ]]; then
  ok "SSH key already exists at $SSH_KEY"
else
  GIT_EMAIL=$(git config -f "$DOTFILES/git/.gitconfig" user.email)
  info "Generating ed25519 SSH key for $GIT_EMAIL"
  mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
  ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$SSH_KEY" -N ""
  eval "$(ssh-agent -s)"
  ssh-add --apple-use-keychain "$SSH_KEY"
  ok "SSH key generated and added to agent"
fi

if gh auth status &>/dev/null; then
  ok "Already authenticated with GitHub"
else
  info "Launching gh auth login — choose: GitHub.com → SSH → upload your key"
  gh auth login
fi

git lfs install
ok "Git LFS enabled"

# ─── 9. nvm + Node.js ────────────────────────────────────────────────────────

step "9 / 11  nvm + Node.js 22"
export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  ok "nvm already installed"
else
  info "Installing nvm v0.40.3…"
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
  ok "nvm installed"
fi

# shellcheck source=/dev/null
source "$NVM_DIR/nvm.sh"

if nvm ls 22 2>/dev/null | grep -q "v22"; then
  ok "Node 22 already installed"
else
  nvm install 22
  nvm alias default 22
  ok "Node 22 installed and set as default"
fi

# ─── 10. macOS apps ───────────────────────────────────────────────────────────

step "10 / 11  macOS apps"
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
ok "macOS apps installed"

# ─── 11. System preferences ───────────────────────────────────────────────────

step "11 / 11  System preferences"
defaults write com.apple.dock tilesize -integer 42 && killall Dock
ok "Dock tile size → 42"

# ─── Done ─────────────────────────────────────────────────────────────────────

echo -e "\n${GREEN}${BOLD}✓  Bootstrap complete!${RESET}\n"
echo -e "${BOLD}  A few manual steps remain:${RESET}"
echo -e "  1. ${BOLD}tmux plugins${RESET}   — open tmux, press Ctrl-b then I"
echo -e "  2. ${BOLD}Neovim plugins${RESET} — run \`nvim\` once (lazy.nvim auto-bootstraps)"
echo -e "  3. ${BOLD}Ghostty${RESET}        — if not installed via brew above, get it at ghostty.org"
echo -e "  4. ${BOLD}Manual apps${RESET}    — Codex (openai.com) and Kiro (aws.amazon.com)"
echo -e "  5. ${BOLD}Login Items${RESET}    — add Rectangle, Caffeine, Notion in System Settings"
echo -e "  6. ${BOLD}New terminal${RESET}   — open a new tab to pick up the new shell config\n"
