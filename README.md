# dotfiles

Personal config for zsh, git, tmux and neovim.

## New machine

Use macOS or the current Ubuntu LTS (26.04 LTS).

```bash
git clone <this repo> ~/work/dotfiles
cd ~/work/dotfiles
./install.sh
```

`install.sh` is safe to rerun. It uses Homebrew and `Brewfile` on macOS and apt
on Ubuntu for packages including Starship. It also installs Oh My Zsh and Rust
(plus `tree-sitter-cli` via cargo on Ubuntu, which nvim-treesitter needs) and
sets up the configs below. Existing real files at symlink destinations are
moved to `*.bak.<timestamp>`.

| Repo path | Linked to |
|---|---|
| `_zshrc` | `~/.config/zsh/dotfiles.zsh`, sourced by `~/.zshrc` |
| `_gitconfig` | `~/.gitconfig` |
| `_tmux.conf` | `~/.tmux.conf` (tuned for claude/codex over ssh) |
| `.config/nvim` | `~/.config/nvim` |

`vim/` is the legacy plain-vim setup (`vim/set_vim.sh`); not installed by default.

## Zsh on multiple machines

Edit `_zshrc` for settings you want on every machine. `~/.zshrc` is a regular
file so device tools such as Aikido can manage their certificate settings locally.
Keep your own machine-specific settings in `~/.zshrc.local`.

If `~/.zshrc` still links directly to `_zshrc`, save any machine-specific lines
from `_zshrc` before upgrading. Run `./install.sh` to create the regular
`~/.zshrc`, then put those lines below its `source` line.

## Remote machines

Only tmux config is needed: `ln -s ~/dotfiles/_tmux.conf ~/.tmux.conf`.
