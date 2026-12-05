# dotfiles-emacs

Minimal Emacs config for Rust development and reviewing changes made by
Claude Code, via Magit. See `CHEATSHEET.md` for the full keybinding reference.

## Setup on a new machine

Works on macOS and Debian/Ubuntu. Back up an existing config first
(`mv ~/.emacs.d ~/.emacs.d.bak`), then:

```sh
git clone https://github.com/jayeshbcodes/dotfiles-emacs.git ~/.emacs.d
~/.emacs.d/bootstrap.sh
```

`bootstrap.sh` is safe to re-run; each step skips what's already there. It:

1. checks for **Emacs 29+** (built-in `eglot` needs it; this was built
   against 31) and installs it with `brew`/`apt` if missing. Ubuntu's apt
   Emacs can be too old: then use `sudo snap install emacs --classic`;
2. installs the Xcode command-line tools (macOS) or `build-essential` and a
   clipboard tool, `xclip`/`wl-clipboard` (Linux), for `xclip-mode`;
3. installs **Rust** with rustup, plus `rust-analyzer`, `rustfmt`, `clippy`
   and `rust-src`;
4. clones **[rust-viz](https://github.com/jayeshbcodes/rust-viz)** to
   `~/rust-viz` (or pulls it) and runs `cargo install --path ~/rust-viz`;
5. installs **rustlings** if it isn't there;
6. adds one line to `~/.zshrc` (or `~/.bashrc`) that sources
   `shell/rust.sh`: `~/.cargo/bin` on `PATH`, and the `rl` alias
   (rustlings, opening exercises in the running Emacs);
7. downloads the Emacs packages (`magit`, `rust-mode`, `which-key`,
   `company`, `markdown-mode`, `xclip`) by loading `init.el` once.

Then open a new shell and run `emacs -nw`.

On an offline box, run it once with network, or copy `~/.emacs.d/elpa/` over
from a machine that has it (it's gitignored).

### What stays on each machine

- `~/tideaBoard` (tidyboard) isn't in git; `init.el` skips it when the
  folder is missing, and skips rust-viz the same way.
- Practice repos (`~/rust-book`, the rustlings workspace) are local git
  repos without remotes. Push them to (private) GitHub repos to carry your
  progress across.
