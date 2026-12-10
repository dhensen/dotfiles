[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/dhensen/dotfiles)

# Dotfiles

# Install

Run install script

## Manually

Or select subfolders to stow selectively:

```
stow zsh -t "$HOME"
stow tmux -t "$HOME"
```

## TPM

```
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

## Private API keys

API keys belong in `$HOME/.config/dotfiles/secrets.env`, outside this repository.
The file is loaded automatically by `zsh/.zprofile` and `zsh/.zshrc`, so every new shell has the keys.

Create it with permissions that allow only your user to read and write it:

```sh
mkdir -p "$HOME/.config/dotfiles"
chmod 700 "$HOME/.config/dotfiles"
touch "$HOME/.config/dotfiles/secrets.env"
chmod 600 "$HOME/.config/dotfiles/secrets.env"
```

Add keys using shell export syntax, replacing the placeholders with real values:

```sh
export ANTHROPIC_API_KEY='...'
export OPENAI_API_KEY='...'
export TAVILY_API_KEY='...'
```

Start a new login shell or load the file into the current shell with:

```sh
source "$HOME/.config/dotfiles/secrets.env"
```

Never commit `secrets.env` or paste real keys into tracked configuration files.

## Default browser

Links open in the browser that is already running. `$BROWSER` and the desktop's
http/https handler both point at `~/bin/browser`, which picks the running browser.
When several are running it picks the one focused last on Hyprland, or the first in
`$BROWSER_ORDER` elsewhere. When none is running it starts the first one in that list.
Run once per machine, so desktop apps use it too:

```sh
~/bin/browser --install    # writes net.local.browser.desktop, sets it for http/https
~/bin/browser --which      # the browser a link would open in right now
```

## Switching barleduc to main (pending)

barleduc's setup was merged into `main` (then `master`) on 2026-12-06 (`hypr/.config/hypr/hosts/barleduc.lua`,
`waybar/.config/waybar/barleduc/`, `scripts/bin/zshrc_barleduc`), but the machine itself
still has the old `barleduc` branch checked out. `~/dotfiles` is the live config, and
Hyprland reloads `hyprland.lua` on every write, so switch in one step, never via an
older local `main`/`master`.

Run on barleduc, in a terminal inside Hyprland:

```sh
cd ~/dotfiles
git status                      # note anything uncommitted
git stash push -m "barleduc before main switch"   # only if there was something
git fetch --prune
git checkout -B main origin/main                    # one step to the current main
git branch -u origin/main
git branch -D master 2>/dev/null                    # old local branch, if any
```

Clean up links to files that no longer exist (`~/.zshenv` and `~/.config/sway`), then
link the packages that are new on main:

```sh
find ~ -maxdepth 3 -xtype l -lname '*dotfiles*' -print -delete
stow -n -v hypr waybar kanshi zsh -t ~              # dry run first, then without -n
~/bin/browser --install                             # links open in the running browser
```

Check Hyprland, then log out and back in so the session starts from the new files
(waybar now reads `~/.config/waybar/barleduc/`, hypridle `~/.config/hypr/hosts/barleduc/`):

```sh
Hyprland --verify-config --config ~/.config/hypr/hyprland.lua   # expect "config ok"
hyprctl reload && hyprctl configerrors                          # expect no output
zsh -lic 'echo $ZSH_THEME'                                      # expect gianu
```

After logging back in, check `Super+/` (key binds), the lock screen (`Super+Escape`) and
waybar. When all is well, delete the old branch from any machine:

```sh
git tag archive/barleduc origin/barleduc && git push origin --delete barleduc
```

Then remove this section.
