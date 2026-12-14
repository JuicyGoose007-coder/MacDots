# ============================================================================
# ZINIT INITIALIZATION
# ============================================================================

ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

source "${ZINIT_HOME}/zinit.zsh"
unalias zi 2>/dev/null || true 

# ============================================================================
# EDITOR
# ============================================================================

export EDITOR="nvim"
export VISUAL="nvim"
export COLORTERM="truecolor"

# ============================================================================
# HISTORY CONFIGURATION
# ============================================================================

HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history

setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_VERIFY
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_REDUCE_BLANKS

# Check whether the first word is a command or an AUTO_CD directory
_is_real_cmd() {
  local cmd=${${(zA)1}[1]}  # Keep a single word from being indexed as letters
  whence -- "$cmd" >/dev/null || [[ -d ${~cmd} ]]
}

zshaddhistory() {
  _is_real_cmd "$1" || return 2
}

# ============================================================================
# PLUGINS & TOOLS
# ============================================================================

zinit ice depth=1 wait"!" lucid atload'zvm_init'
zinit light jeffreytse/zsh-vi-mode

# zinit ice wait lucid
# zinit light zdharma-continuum/fast-syntax-highlighting

# Deja: Ctrl+E accepts suggestions; Ctrl+N cycles suggestions
# Ghostty and Kitty map Cmd+E to Ctrl+E; Tab uses zsh completion
export DEJA_ACCEPT_KEY='^E'
export DEJA_CYCLE_KEY='^N'
export DEJA_TOGGLE_KEY=''  # Reserve Ctrl+X for Ctrl+X Ctrl+K and Ctrl+X Ctrl+L

# Filter typos from Deja history, which bypasses zshaddhistory
# Recheck this private function override after Deja updates
_deja_skip_typos() {
  (( $+functions[_deja_history_ignored] )) || return
  functions[_deja_history_ignored_orig]=$functions[_deja_history_ignored]
  _deja_history_ignored() {
    _deja_history_ignored_orig "$1" || ! _is_real_cmd "$1"
  }
}
zinit ice wait"0" lucid depth=1 pick"deja.plugin.zsh" atload'_deja_skip_typos'
zinit light Giammarco-Ferranti/deja

zinit ice wait lucid blockf atpull'zinit creinstall -q .'
zinit light zsh-users/zsh-completions

zinit ice wait lucid
zinit light Aloxaf/fzf-tab

zinit ice wait lucid atload'eval "$(zoxide init zsh)"; alias cd=z'
zinit light ajeetdsouza/zoxide

# ============================================================================
# COMPLETION & AUTOCOMPLETE
# ============================================================================

autoload -Uz compinit && compinit
zinit cdreplay -q

zstyle ':completion::complete:*' use-cache 1
zstyle ':completion::complete:*' cache-path ~/.zsh/cache
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu select
zstyle ':completion:*' insert-tab false  # Tab on an empty line opens fzf-tab
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}

# Rosé Pine Moon with transparent main and gutter backgrounds
zstyle ':fzf-tab:*' fzf-flags '--color=fg:#908caa,bg:-1,hl:#ea9a97,fg+:#e0def4,bg+:#393552,hl+:#ea9a97,border:#44415a,header:#3e8fb0,gutter:-1,spinner:#f6c177,info:#9ccfd8,pointer:#c4a7e7,marker:#eb6f92,prompt:#908caa'

# ============================================================================
# FZF CONFIGURATION
# ============================================================================

if command -v fzf >/dev/null 2>&1; then
    # Rosé Pine Moon
    export FZF_DEFAULT_OPTS="--color=fg:#908caa,bg:-1,hl:#ea9a97,fg+:#e0def4,bg+:#393552,hl+:#ea9a97,border:#44415a,header:#3e8fb0,gutter:-1,spinner:#f6c177,info:#9ccfd8,pointer:#c4a7e7,marker:#eb6f92,prompt:#908caa"
    # Catppuccin Mocha (alternative theme)
    # export FZF_DEFAULT_OPTS="--color=bg+:#313244,bg:-1,spinner:#f5e0dc,hl:#89b4fa,fg:#cdd6f4,header:#89b4fa,info:#cba6f7,pointer:#f5e0dc,marker:#a6e3a1,fg+:#cdd6f4,prompt:#cba6f7,hl+:#89b4fa,border:#6c7086,gutter:-1"

    # Gruvbox Dark (alternative theme)
    # export FZF_DEFAULT_OPTS="--color=bg+:#3c3836,bg:#282828,spinner:#8ec07c,hl:#83a598,fg:#d5c4a1,header:#83a598,info:#fabd2f,pointer:#8ec07c,marker:#8ec07c,fg+:#ebdbb2,prompt:#fabd2f,hl+:#83a598"

    # Carbon (alternative theme)
    # export FZF_DEFAULT_OPTS="--color=bg+:#262626,bg:#161616,spinner:#be95ff,hl:#33b1ff,fg:#f2f4f8,header:#33b1ff,info:#be95ff,pointer:#ff7eb6,marker:#3ddbd9,fg+:#f2f4f8,prompt:#be95ff,hl+:#ff7eb6"

    source <(fzf --zsh) 2>/dev/null || true
fi

# ============================================================================
# KEYBINDINGS & SHORTCUTS
# ============================================================================

# Apply custom keybindings after zsh-vi-mode initializes
function zvm_after_init {
  export VIM_INSERT="I"

  bindkey -M viins '^I' expand-or-complete
  bindkey -M viins '^R' history-incremental-search-backward
  bindkey -M viins '^S' history-incremental-search-forward
  bindkey -M viins '^[[1;5C' forward-word
  bindkey -M viins '^[[1;5D' backward-word
  bindkey -M viins '^A' beginning-of-line
  bindkey -M viins '^[e' end-of-line
  bindkey -M viins '^X^K' kill-line
  bindkey -M viins '^X^L' clear-screen
  bindkey -M viins '^U' kill-whole-line
  bindkey -M viins '^W' backward-kill-word
  bindkey -M viins '^[[3~' delete-char
  bindkey -M viins '^[[H' beginning-of-line
  bindkey -M viins '^[[F' end-of-line
}

# ============================================================================
# ALIASES
# ============================================================================

# Sudo alias expansion
alias sudo='sudo '

# Directory listings
if command -v nls >/dev/null 2>&1; then
    alias ls='nls'
    alias ll='nls -la'
    alias la='nls -a'
else
    alias ls='ls --color=auto'
    alias ll='ls -la --color=auto'
    alias la='ls -a --color=auto'
fi

# System
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias h='history'
alias j='jobs'
alias c='clear'
# Graceful restart so "Reopen windows" stays off
alias reboot="osascript -e 'tell application \"loginwindow\" to «event aevtrrst»'"
alias rb='reboot'
alias bup='~/MacDots/home/scripts/brew-update.sh'
alias bclean='~/MacDots/home/scripts/brew-clean.sh'
alias ff='fastfetch'

# Shell
alias reload='exec zsh'

# Neovim & Git
alias nv='nvim'
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gpl='git pull'
alias gl='git log --oneline'
alias gd='git diff'

# LazyGit
alias lg='lazygit'

# tmux
alias tn='tmux new-session -A -s'
alias tl='tmux list-sessions'
alias ta='tmux attach-session -t'
alias td='tmux detach'
alias tk='tmux kill-session -t'

# Zshrc
alias zshrc='nvim ~/.zshrc'

# ============================================================================
# FUNCTIONS
# ============================================================================

# Create a directory and enter it
mkcd() {
    mkdir -p "$1" && builtin cd "$1"
}

# Select and kill processes with fzf; Tab selects multiple processes
# Usage: fkill [signal]
fkill() {
    local pids
    pids=$(ps -ef | sed 1d | fzf -m --header="kill -${1:-15}" | awk '{print $2}')
    [[ -n $pids ]] && echo "$pids" | xargs kill -"${1:-15}"
}

# Kill processes listening on a TCP port
# Usage: killport 3000
killport() {
    local pids
    pids=$(lsof -ti tcp:"$1" -sTCP:LISTEN)
    if [[ -n $pids ]]; then
        echo "$pids" | xargs kill && echo "Killed $(echo $pids | tr '\n' ' ')on port $1"
    else
        echo "Nothing listening on port $1"
    fi
}

# Extract an archive based on its file extension
extract() {
    if [[ -f $1 ]]; then
        case $1 in
            *.tar.bz2) tar xjf $1 ;;
            *.tar.gz)  tar xzf $1 ;;
            *.bz2)     bunzip2 $1 ;;
            *.rar)     unrar x $1 ;;
            *.gz)      gunzip $1 ;;
            *.tar)     tar xf $1 ;;
            *.tbz2)    tar xjf $1 ;;
            *.tgz)     tar xzf $1 ;;
            *.zip)     unzip $1 ;;
            *.Z)       uncompress $1 ;;
            *.7z)      7z x $1 ;;
            *)         echo "Don't know how to extract '$1'" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# ============================================================================
# ADDITIONAL OPTIONS
# ============================================================================

setopt AUTO_CD
setopt CORRECT
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END
setopt EXTENDED_GLOB

unsetopt BEEP

# ============================================================================
# PATH CONFIGURATION
# ============================================================================

# Prioritize Homebrew bin/sbin over /usr/bin after path_helper runs
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

[[ -d "$HOME/.local/bin" ]] && export PATH="$HOME/.local/bin:$PATH"
[[ -d "$HOME/bin" ]] && export PATH="$HOME/bin:$PATH"
[[ -d "$HOME/scripts" ]] && export PATH="$HOME/scripts:$PATH"

# Append Homebrew rustup and Cargo paths so Homebrew rust-analyzer takes priority
[[ -d "/opt/homebrew/opt/rustup/bin" ]] && export PATH="$PATH:/opt/homebrew/opt/rustup/bin"
[[ -d "$HOME/.cargo/bin" ]] && export PATH="$PATH:$HOME/.cargo/bin"

# Use Homebrew OpenJDK instead of the /usr/bin/java stub
[[ -d "/opt/homebrew/opt/openjdk/bin" ]] && export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"

# Configure Homebrew .NET and global tools such as csharp-ls
[[ -d "/opt/homebrew/opt/dotnet/libexec" ]] && export DOTNET_ROOT="/opt/homebrew/opt/dotnet/libexec"
[[ -d "$HOME/.dotnet/tools" ]] && export PATH="$PATH:$HOME/.dotnet/tools"

# ============================================================================
# FINAL SETUP
# ============================================================================

# Export the current vi mode for the prompt
function zvm_after_select_vi_mode {
  unset VIM_NORMAL VIM_INSERT VIM_VISUAL
  case $ZVM_MODE in
    $ZVM_MODE_NORMAL)      export VIM_NORMAL="N" ;;
    $ZVM_MODE_VISUAL)      export VIM_VISUAL="V" ;;
    $ZVM_MODE_VISUAL_LINE) export VIM_VISUAL="VL" ;;
    *)                     export VIM_INSERT="I" ;;
  esac
}

# Starship prompt
export STARSHIP_CONFIG=~/.config/starship/starship.toml
eval "$(starship init zsh)"

# Local overrides
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

# ============================================================================
# KITTY SHELL INTEGRATION
# ============================================================================

 if [[ -n "$KITTY_WINDOW_ID" ]]; then
     if (( $+functions[_ksi_deferred_init] )); then
         precmd_functions=(${precmd_functions:#_ksi_deferred_init} _ksi_deferred_init)
     elif (( $+functions[_ksi_precmd] )); then
         precmd_functions=(${precmd_functions:#_ksi_precmd} _ksi_precmd)
     fi
 fi

# ============================================================================
# BAT CONFIGURATION
# ============================================================================

export BAT_THEME="rose-pine-moon"
# export BAT_THEME="rose-pine"
# export BAT_THEME="Catppuccin Mocha"
# export BAT_THEME="gruvbox-dark"

# ============================================================================
# NVM CONFIGURATION
# ============================================================================

export NVM_DIR="$HOME/.nvm"
# Load NVM when nvm, node, npm, or npx is first used
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
    _load_nvm() {
        unfunction nvm node npm npx
        source "$NVM_DIR/nvm.sh" || return
        [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
        "$@"
    }
    nvm() { _load_nvm nvm "$@"; }
    node() { _load_nvm node "$@"; }
    npm() { _load_nvm npm "$@"; }
    npx() { _load_nvm npx "$@"; }
fi

# ============================================================================
# ZSH-PATINA INTEGRATION
# ============================================================================

# Activate after vi-mode installs its widgets to avoid recursive redraw hooks
_init_zsh_patina() {
    if command -v zsh-patina >/dev/null 2>&1; then
        eval "$(zsh-patina activate)"
    fi
}
zvm_after_init_commands+=(_init_zsh_patina)
