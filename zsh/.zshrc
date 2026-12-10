typeset -U path PATH  # drop duplicate PATH entries

# PATH: this file is shared between macOS and Linux machines, so only prepend
# directories that exist here. The resulting order is the same as before:
# poetry, yarn, yarn global, opencode, libpq, ~/bin, ~/.local/bin, then $PATH.
for _d in "$HOME/.local/bin" "$HOME/bin" /opt/homebrew/opt/libpq/bin "$HOME/.opencode/bin" \
          "$HOME/.config/yarn/global/node_modules/.bin" "$HOME/.yarn/bin" "$HOME/.poetry/bin"; do
    [[ -d "$_d" ]] && path=("$_d" $path)
done
unset _d
export PATH

# Private API keys, kept outside the repo (see README). .zprofile loads them too,
# but terminals such as Konsole start non-login shells that skip .zprofile.
[ -r "$HOME/.config/dotfiles/secrets.env" ] && . "$HOME/.config/dotfiles/secrets.env"

export AI_COMMIT_ENV_FILE="$HOME/.env.ai-commit"
export DOCKER_CLI_HINTS=false
export EDITOR=nvim
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

export ZSH="$HOME/.oh-my-zsh"
# Per-host settings that must exist before oh-my-zsh loads (such as the theme)
# go in ~/bin/zshrc_pre_$HOST; everything else goes in ~/bin/zshrc_$HOST.
[ -f "$HOME/bin/zshrc_pre_$HOST" ] && . "$HOME/bin/zshrc_pre_$HOST"
ZSH_THEME="${ZSH_THEME:-robbyrussell}"

COMPLETION_WAITING_DOTS="true"
HIST_STAMPS="yyyy-mm-dd"
SAVEHIST=100000
HISTSIZE=10000

plugins=(
  git
  autojump
  docker
)

source $ZSH/oh-my-zsh.sh

# Show the number of registered worktrees when a repository has more than one.
git_worktree_prompt_info() {
    local worktree_count
    worktree_count=$(command git worktree list --porcelain 2>/dev/null \
        | command grep -c '^worktree ')

    if (( worktree_count > 1 )); then
        print -n "%{$fg_bold[cyan]%}[wt:${worktree_count}]%{$reset_color%} "
    fi
}

setopt PROMPT_SUBST
PROMPT+='$(git_worktree_prompt_info)'

eval "$(direnv hook zsh)"

# Aliases
alias gst='git status'
alias ga='git add'
alias gco='git checkout'
alias gl='git pull'
alias gc='git commit --verbose'
alias gp='git push'
alias gd='git diff'
alias gdca='git diff --cached'
alias grv='git remote --verbose'

alias nvim=nvim_auto_address
alias vim=nvim
alias vimdiff='nvim -d'
alias sudovimdiff='SUDO_EDITOR=vimdiff sudoedit'
alias zv="vim ~/.zshrc"
alias ta='tmux attach || tmux new'
alias tk='tmux kill-server'
alias hf='history | fzf'
alias ass=ssh-add
alias lsblk-clean='lsblk -o NAME,MAJ:MIN,RM,SIZE,RO,TYPE,MOUNTPOINT'
if [[ "$OSTYPE" == "darwin"* ]]; then
    alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
fi
alias v=edit
alias n2='nvim --clean -u ~/.config/nvim/init2.lua'

function nvim_auto_address() {
    local socket_path="/tmp/nvim-$(date +%s%N)"
    NVIM_LISTEN_ADDRESS=$socket_path command nvim "$@"
}

function genpasswd() {
    local l=$1
    [ "$l" = "" ] && l=20
    tr -dc A-Za-z0-9_ < /dev/urandom | head -c ${l} | xargs
}

edit() {
    if git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
        WINDOW_NAME=$(basename $(git rev-parse --show-toplevel))
    else
        WINDOW_NAME=$(basename $PWD)
    fi
    WINDOW_NAME="${WINDOW_NAME//%20/-}"
    echo ${WINDOW_NAME}
    tmux rename-window -t${TMUX_PANE} "${WINDOW_NAME}"
    tmux split-window -v -l 30%
    tmux select-pane -t0
    nvim "${1}"
}

lr_codex() {
  landrun \
    --ldd --add-exec \
    --rw "$(pwd)" \
    codex --yolo
}

lr_claude() {
  landrun \
    --ldd --add-exec \
    --rw "$(pwd)" \
    claude --dangerously-skip-permissions
}

if [[ "$OSTYPE" != "darwin"* ]]; then
    alias feh='feh --scale-down'
    # plain ssh-add loads every default key (id_rsa, id_ed25519, ...); not on macOS
    alias sa='ssh-add'
    alias bim=vim

    if [ -f ~/.dircolors ]; then
        eval "$(dircolors ~/.dircolors)"
    fi

    # the browser that is already running, see ~/bin/browser
    export BROWSER="$HOME/bin/browser"
    export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"

    if [ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
        source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    fi
fi

zstyle ":completion:*:commands" rehash 1

command -v ranger >/dev/null && export RANGER_LOAD_DEFAULT_RC=FALSE
export LESS="-R -F -X $LESS"
export AWS_EC2_METADATA_DISABLED=true
if [ -f "$HOME/bin/zshrc_$HOST" ]; then
    . "$HOME/bin/zshrc_$HOST"
fi

# aws-login (in ~/bin/aws_login) wraps aws-vault; only load it where that exists.
if [ -f "$HOME/bin/aws_login" ] && command -v aws-vault >/dev/null; then
    source "$HOME/bin/aws_login"
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

source "$HOME/bin/tmux-auto-window-name"

# Greenchoice shell setup (claude wrapper, gwa); only present on machines with the Greenchoice repos.
if [ -f "$HOME/work/greenchoice/config/init.zsh" ]; then
    source "$HOME/work/greenchoice/config/init.zsh"
fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
