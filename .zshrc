export ZSH="$HOME/.oh-my-zsh"

ZSH=~/.oh-my-zsh
ZSH_CUSTOM=~/.zsh-custom
ZSH_THEME=""
ZSH_COLORIZE_CHROMA_FORMATTER=terminal256
ZSH_DISABLE_COMPFIX=true

plugins=(
  brew git golang vi-mode kubectl
)

source $ZSH/oh-my-zsh.sh

export STARSHIP_CONFIG="$HOME/.starship.toml"
eval "$(starship init zsh)"

# bigger history
HISTSIZE=10000000
SAVEHIST=10000000

# -- START: set show-mode-in-prompt --
function zle-keymap-select zle-line-init
{
    # change cursor shape in iTerm2
    case $KEYMAP in
        vicmd)      print -n -- "\E]50;CursorShape=0\C-G";;  # block cursor
        viins|main) print -n -- "\E]50;CursorShape=1\C-G";;  # line cursor
    esac

    zle reset-prompt
    zle -R
}

function zle-line-finish
{
    print -n -- "\E]50;CursorShape=0\C-G"  # block cursor
}

zle -N zle-line-init
zle -N zle-line-finish
zle -N zle-keymap-select
# -- END: set show-mode-in-prompt --

#bindkey "^R" history-incremental-search-backward
#bindkey "^P" history-beginning-search-backward
#bindkey "^N" history-beginning-search-forward
bindkey -M viins 'jk' vi-cmd-mode
export KEYTIMEOUT=20

[[ -s "/Users/a.bolatov/.gvm/scripts/gvm" ]] && source "/Users/a.bolatov/.gvm/scripts/gvm"


# dh-secret-scanner-git-wrapper
git() {
    command git "$@"
    local ret=$?
    if [[ $ret -eq 0 && "$1" == "clone" ]]; then
        local last_arg="${@[-1]}"
        local target_dir=""
        
        if [[ -d "$last_arg/.git" ]]; then
            target_dir="$last_arg"
        else
            # Assume last arg is URL, try to derive dir
            local url="$last_arg"
            local basename=$(basename "$url" .git)
            if [[ -d "$basename/.git" ]]; then
                target_dir="$basename"
            fi
        fi
        
        if [[ -n "$target_dir" ]]; then
            echo "dh-secret-scanner: Initializing in $target_dir..."
            (cd "$target_dir" && dh-secret-scanner init)
        fi
    fi
    return $ret
}

gh() {
    command gh "$@"
    local ret=$?
    if [[ $ret -eq 0 && "$1" == "repo" && "$2" == "clone" ]]; then
        local last_arg="${@[-1]}"
        local target_dir=""
        
        if [[ -d "$last_arg/.git" ]]; then
            target_dir="$last_arg"
        else
            # Assume last arg is repo name or URL
            local url="$last_arg"
            local basename=$(basename "$url" .git)
            if [[ -d "$basename/.git" ]]; then
                target_dir="$basename"
            fi
        fi
        
        if [[ -n "$target_dir" ]]; then
            echo "dh-secret-scanner: Initializing in $target_dir..."
            (cd "$target_dir" && dh-secret-scanner init)
        fi
    fi
    return $ret
}
export HOMEBREW_GITHUB_API_TOKEN=$(gh auth token)

export NVM_DIR="$HOME/.nvm"
  [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm
  [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completion
