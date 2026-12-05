#!/usr/bin/env bash
# Set up this Emacs + Rust learning environment on a new machine (macOS or
# Debian/Ubuntu). Safe to re-run: each step skips what's already there.
#
#   git clone https://github.com/jayeshbcodes/dotfiles-emacs.git ~/.emacs.d
#   ~/.emacs.d/bootstrap.sh
set -euo pipefail

step() { printf '\n==> %s\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

os="$(uname -s)"
if [ "$os" = Darwin ]; then
    install_pkg() { brew install "$@"; }
    have brew || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
elif have apt-get; then
    install_pkg() { sudo apt-get install -y "$@"; }
    sudo apt-get update -qq
else
    install_pkg() { echo "Install manually: $*"; }
fi

step "Emacs 29+ (needed for built-in eglot)"
have emacs || install_pkg emacs
ver="$(emacs --batch --eval '(princ emacs-major-version)' 2>/dev/null || echo 0)"
if [ "$ver" -lt 29 ]; then
    echo "Emacs $ver is too old. On Ubuntu: sudo snap install emacs --classic"
    exit 1
fi
echo "Emacs $ver"

step "Build tools and clipboard"
if [ "$os" = Darwin ]; then
    # rustc links with the Xcode command-line tools (they also bring git).
    xcode-select -p >/dev/null 2>&1 || { xcode-select --install; echo "Re-run after the Xcode tools finish installing."; exit 1; }
fi
have git || install_pkg git
if [ "$os" != Darwin ]; then
    have cc || install_pkg build-essential  # rustc needs a linker
    # xclip-mode in terminal Emacs copies/pastes through one of these.
    have xclip || have wl-copy || install_pkg xclip wl-clipboard
fi

step "Rust toolchain"
if ! have rustup && [ ! -x "$HOME/.cargo/bin/rustup" ]; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi
export PATH="$HOME/.cargo/bin:$PATH"
rustup component add rust-analyzer rustfmt clippy rust-src

step "rust-viz"
if [ -d "$HOME/rust-viz/.git" ]; then
    git -C "$HOME/rust-viz" pull --ff-only
else
    git clone https://github.com/jayeshbcodes/rust-viz.git "$HOME/rust-viz"
fi
cargo install --path "$HOME/rust-viz"

step "rustlings"
have rustlings || [ -x "$HOME/.local/rustlings-main/bin/rustlings" ] || cargo install rustlings

step "Shell: PATH and the rl alias"
case "$(basename "${SHELL:-bash}")" in
    zsh) rc="$HOME/.zshrc" ;;
    *) rc="$HOME/.bashrc" ;;
esac
line='[ -f ~/.emacs.d/shell/rust.sh ] && . ~/.emacs.d/shell/rust.sh'
if ! grep -qF ".emacs.d/shell/rust.sh" "$rc" 2>/dev/null; then
    printf '\n# Emacs + Rust learning setup\n%s\n' "$line" >> "$rc"
    echo "Added to $rc"
else
    echo "$rc already sources it"
fi

step "Emacs packages (first download)"
emacs --batch -l "$HOME/.emacs.d/init.el" >/dev/null 2>&1 && echo "installed"

printf '\nDone. Open a new shell, then: emacs -nw\n'
