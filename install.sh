#!/usr/bin/env bash
# Bootstrap a new machine on macOS or the current Ubuntu LTS. Safe to re-run.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname)"

# link <source in repo> <target>: symlink, backing up any existing real file
link() {
  local src="$DOTFILES/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.bak.$(date +%s)"
    echo "backed up $dst"
  fi
  ln -sfn "$src" "$dst"
  echo "linked $dst -> $src"
}

install_zshrc() {
  local src="$DOTFILES/_zshrc" dst="$HOME/.zshrc" tmp
  local loader='[[ ! -r "$HOME/.config/zsh/dotfiles.zsh" ]] || source "$HOME/.config/zsh/dotfiles.zsh"'

  link _zshrc "$HOME/.config/zsh/dotfiles.zsh"
  if [ ! -L "$dst" ] && [ -f "$dst" ] && grep -Fxq -- "$loader" "$dst"; then
    return
  fi
  if [ -d "$dst" ]; then
    printf 'Expected a file at %s\n' "$dst" >&2
    return 1
  fi

  tmp=$(mktemp "$HOME/.zshrc.tmp.XXXXXX")
  printf '%s\n' "$loader" > "$tmp"
  if [ -f "$dst" ] && [ ! "$dst" -ef "$src" ]; then
    printf '\n' >> "$tmp"
    cat "$dst" >> "$tmp"
  fi
  mv -f "$tmp" "$dst"
  echo "configured $dst"
}

# --- Packages ---
if [ "$OS" = Darwin ]; then
  if ! brew_bin=$(command -v brew); then
    brew_bin=/usr/local/bin/brew
    if [ "$(uname -m)" = arm64 ]; then
      brew_bin=/opt/homebrew/bin/brew
    fi
    if [ ! -x "$brew_bin" ]; then
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
  fi
  brew_env=$("$brew_bin" shellenv bash)
  eval "$brew_env"
  "$brew_bin" bundle --file="$DOTFILES/Brewfile"
elif [ "$OS" = Linux ]; then
  sudo apt update -y
  sudo apt install -y zsh tmux git curl clang cmake protobuf-compiler unzip \
    pkg-config libssl-dev fzf fd-find ripgrep bat starship git-filter-repo awscli
  command -v nvim >/dev/null || sudo snap install nvim --classic
  [ "$(basename "$SHELL")" = zsh ] || sudo chsh -s "$(command -v zsh)" "$(whoami)"
  # Ubuntu renames fd -> fdfind and bat -> batcat; expose the usual names
  mkdir -p "$HOME/.local/bin"
  command -v fd      >/dev/null || ln -sfn "$(command -v fdfind)" "$HOME/.local/bin/fd"
  command -v bat     >/dev/null || ln -sfn "$(command -v batcat)" "$HOME/.local/bin/bat"
fi

# --- Oh My Zsh ---
install_zshrc
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# --- Rust ---
if ! command -v rustup >/dev/null && [ ! -d "$HOME/.cargo" ]; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-update-default-toolchain
fi
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# --- tree-sitter CLI (nvim-treesitter needs >= 0.26.1; apt's is older, brew's is fine) ---
if [ "$OS" = Linux ] && [ ! -x "$HOME/.cargo/bin/tree-sitter" ]; then
  cargo install --locked tree-sitter-cli
fi

# --- Config files ---
link _gitconfig   "$HOME/.gitconfig"
link _tmux.conf   "$HOME/.tmux.conf"
link .config/nvim "$HOME/.config/nvim"

echo "Done. Open a new terminal; start nvim once to install plugins."
