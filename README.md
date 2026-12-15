# dotfiles

Personal configuration managed with [GNU Stow](https://www.gnu.org/software/stow/). Only Neovim is in use; the Alacritty and tmux configs are kept for reference and are not stowed (Rex replaced both).

## Structure

| Package    | Config path                  | Status          |
|------------|------------------------------|-----------------|
| `nvim`     | `~/.config/nvim`             | in use          |
| `alacritty`| `~/.config/alacritty`        | kept, unstowed  |
| `tmux`     | `~/.tmux.conf`               | kept, unstowed  |

## Install

```bash
git clone https://github.com/lakarpusky/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
stow nvim
```

To bring back the old terminal setup: `stow alacritty tmux`.
