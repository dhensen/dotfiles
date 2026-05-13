typeset -U path PATH

path_prepend_once() {
    [[ -d "$1" ]] && path=("$1" $path)
}

path_prepend_once "$HOME/.local/bin"

export PYENV_ROOT="$HOME/.pyenv"
command -v pyenv >/dev/null || path_prepend_once "$PYENV_ROOT/bin"
eval "$(pyenv init -)"

export npm_config_prefix="$HOME/.local"

xinput set-prop "Logitech Wireless Receiver Mouse" 314 0 2>/dev/null

export WINIT_X11_SCALE_FACTOR=1

typeset -U path PATH
export PATH
