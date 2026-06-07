# ~/.zshrc

# -----------------------------
# Auto-start tmux
# Must come first — tmux needs raw terminal access before p10k instant prompt.
# No -s flag = auto-numbered sessions (0, 1, 2 ...), so each new tab is always fresh.
# -----------------------------
if command -v tmux >/dev/null 2>&1; then
  if [[ -z "$TMUX" && -n "$PS1" && "$TERM_PROGRAM" != "vscode" ]]; then
    exec tmux new-session
  fi
fi

# -----------------------------
# Powerlevel10k instant prompt
# Initialisation code requiring console input must go above this block.
# -----------------------------
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# -----------------------------
# Sensible shell defaults
# -----------------------------
export EDITOR="code"
export VISUAL="code"
export LANG="en_GB.UTF-8"

export PATH="$HOME/.local/bin:$PATH"

# -----------------------------
# History
# -----------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_FIND_NO_DUPS
setopt EXTENDED_HISTORY

# -----------------------------
# Better completion
# -----------------------------
autoload -Uz compinit
fpath=($(brew --prefix)/share/zsh-completions $fpath)
compinit

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' completions 1
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.zsh/.zcompcache

# -----------------------------
# Useful shell behaviour
# -----------------------------
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

# -----------------------------
# Aliases — navigation
# -----------------------------
alias ll="ls -lah"
alias la="ls -A"
alias l="ls -CF"
alias ..="cd .."
alias ...="cd ../.."
alias home="cd"

# -----------------------------
# Aliases — git
# -----------------------------
alias gs="git status -sb"
alias ga="git add"
alias gc="git commit"
alias gca="git commit -a"
alias gp="git push"
alias gl="git pull"
alias gd="git diff"
alias gco="git checkout"
alias gb="git branch"

# -----------------------------
# Aliases — misc
# -----------------------------
alias c="claude"
alias cls="clear"

# -----------------------------
# Modern CLI replacements
# -----------------------------
command -v eza >/dev/null 2>&1 && alias ls="eza --icons"
command -v bat >/dev/null 2>&1 && alias cat="bat"

# -----------------------------
# Tab/window title
# -----------------------------
set_terminal_title() {
  print -Pn "\e]0;%1~\a"
}
precmd_functions+=(set_terminal_title)

# -----------------------------
# Autosuggestions
# -----------------------------
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
bindkey '^f' autosuggest-accept

# -----------------------------
# Powerlevel10k — must load after tmux starts
# -----------------------------
source $(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# -----------------------------
# Syntax highlighting — must be last
# -----------------------------
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# -----------------------------
# Project-specific env vars
# Add your own below — do not commit secrets here.
# Example:
#   export AWS_PROFILE=<your-profile>
#   export CDK_DEFAULT_ACCOUNT=<your-account-id>
# -----------------------------
