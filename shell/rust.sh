# Rust-learning shell setup, sourced from ~/.zshrc or ~/.bashrc
# (bootstrap.sh adds the line). Works in zsh and bash.

export PATH="$HOME/.cargo/bin:$PATH"

# Rustlings: `c` on an exercise in the list opens it in the running Emacs
# (needs the Emacs server from ~/.emacs.d/init.el). Prefers a main-branch
# build in ~/.local/rustlings-main if there is one.
if [ -x "$HOME/.local/rustlings-main/bin/rustlings" ]; then
    alias rl='~/.local/rustlings-main/bin/rustlings --edit-cmd "emacsclient -n"'
else
    alias rl='rustlings --edit-cmd "emacsclient -n"'
fi
