# Read by every zsh, login or not. greetd starts Hyprland without a login shell,
# so anything in .zprofile never reaches the terminals opened from it.

export PYENV_ROOT="$HOME/.pyenv"
export npm_config_prefix="$HOME/.local"

typeset -U path # no duplicate entries
# (N/) only adds a directory when it exists
path=(
    $HOME/bin
    $HOME/.local/bin
    $HOME/.poetry/bin(N/)
    $PYENV_ROOT/bin(N/)
    $HOME/.yarn/bin(N/)
    $HOME/.config/yarn/global/node_modules/.bin(N/)
    $path
)
