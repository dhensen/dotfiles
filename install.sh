#!/usr/bin/env bash

set -e

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Arch Linux dependencies
yay -S --needed --noconfirm $(grep -v "^#" "$DIR/dependencies")

# using stow to deploy dotfiles
cd "$DIR" && stow */ -t "$HOME"

# http/https links open in the browser that is already running
"$DIR/scripts/bin/browser" --install

if [ -n "$DISPLAY" ]; then
    xrdb -merge ~/.Xresources
fi

if [ -f ~/.env ]; then
    echo "a .env file already exists in your home dir, if you experience problems please manually diff ~/.env with dotfile/.env.dist"
else
    cp "$DIR/.env.dist" ~/.env
    echo "Created ~/.env for you, please change it to match your systems configuration"
fi

sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"

if [ ! -f ~/.zshrc_brand_spanking_new ] && [ -f ~/.zshrc.pre-oh-my-zsh ]; then
    mv ~/.zshrc ~/.zshrc_brand_spanking_new
    mv ~/.zshrc.pre-oh-my-zsh ~/.zshrc
fi

