# ~/.zshrc

# ---- Environment -------------------------------------------------------------
# Set first, so tools installed in these directories are found further down.
typeset -U path PATH   # no duplicate entries
path+=("$HOME/.local/bin" "$HOME/go/bin")
# path+=(/opt/nvim-linux-x86_64/bin)
export PATH

export EDITOR='nvim'
export VISUAL='nvim'

# LS colors (needed before the completion styling)
eval "$(dircolors -b)"
[[ -r ~/.local/share/lscolors.sh ]] && source ~/.local/share/lscolors.sh

# ---- Zinit -------------------------------------------------------------------
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"

# Download zinit on first start
if [[ ! -d "$ZINIT_HOME/.git" ]]; then
  mkdir -p "${ZINIT_HOME:h}"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

source "$ZINIT_HOME/zinit.zsh"

# Emacs keybindings, even though EDITOR is vi-like.
# Before the plugins, so it doesn't reset their bindings.
bindkey -e

# Home/End; terminals send either form
bindkey '^[[H' beginning-of-line
bindkey '^[OH' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[OF' end-of-line

# Delete, Ctrl-Left/Right
bindkey '^[[3~' delete-char
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

# ---- Prompt ------------------------------------------------------------------
# Settings live in ~/.config/spaceship.zsh
zinit ice depth=1; zinit light spaceship-prompt/spaceship-prompt

# ---- Completions and snippets ------------------------------------------------
zinit light zsh-users/zsh-completions

zinit snippet OMZL::git.zsh
zinit snippet OMZP::git                 # git aliases: gst, gco, gp, ...
zinit snippet OMZP::sudo                # Esc Esc puts sudo in front of the command
zinit snippet OMZP::command-not-found   # suggests the package to install
# zinit snippet OMZP::aws
# zinit snippet OMZP::kubectl
# zinit snippet OMZP::kubectx

autoload -Uz compinit && compinit
zinit cdreplay -q

# ---- Plugins -----------------------------------------------------------------
# Order matters: fzf-tab after compinit and before the plugins that wrap
# widgets; history-substring-search after syntax-highlighting.
(( $+commands[fzf] )) && zinit light Aloxaf/fzf-tab
zinit light MichaelAquilina/zsh-auto-notify
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-history-substring-search

# ---- History -----------------------------------------------------------------
HISTSIZE=5000
SAVEHIST=$HISTSIZE
HISTFILE=~/.zsh_history
setopt share_history
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_find_no_dups
setopt hist_ignore_space   # commands starting with a space are not saved

# ---- Keybindings -------------------------------------------------------------
# Up/Down; terminals send either form
bindkey '^[[A' history-substring-search-up
bindkey '^[OA' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[OB' history-substring-search-down
bindkey '^P' history-substring-search-up
bindkey '^N' history-substring-search-down

# ---- Completion styling ------------------------------------------------------
zstyle ':completion:*' completer _expand _complete _correct _approximate
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=* l:|=*'
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' verbose true
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

if (( $+commands[fzf] )); then
  # fzf-tab draws the menu, so zsh's own must be off
  zstyle ':completion:*' menu no
  zstyle ':completion:*:descriptions' format '[%d]'
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color=always $realpath'
  zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color=always $realpath'
else
  zstyle ':completion:*' menu select=2
  zstyle ':completion:*' format 'Completing %d'
fi

# ---- Aliases -----------------------------------------------------------------
alias ls='ls --color=auto'

# ---- Tools -------------------------------------------------------------------
# fzf: Ctrl-R history, Ctrl-T files, Alt-C cd
if (( $+commands[fzf] )); then
  if fzf --zsh &>/dev/null; then
    source <(fzf --zsh)
  elif [[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]]; then
    source /usr/share/doc/fzf/examples/key-bindings.zsh   # fzf older than 0.48 from apt
  fi
fi

if (( $+commands[eza] )); then
  alias ls="eza --icons --git -a"
  alias ll="eza -l --icons --git -a"
  alias lt="eza --tree --level=2 --long --icons --git -a"
fi

# nvm
export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"

# zoxide: makes cd learn your directories. Keep this last.
(( $+commands[zoxide] )) && eval "$(zoxide init --cmd cd zsh)"
