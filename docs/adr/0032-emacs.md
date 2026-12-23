# Emacs

Only the binary is managed by the flake. `~/.emacs.d` is the hand-rolled configuration and keeps installing packages itself through package.el (MELPA), which needs a writable `elpa/` and `eln-cache/`.

Darwin hosts use the homebrew emacs-plus build (tap and cask declared in `modules/darwin/app.nix`), so no nix package is installed there. poi and taihou are headless and driven over ssh and tmux, so they get `emacs-nox`, which keeps the GTK and X libraries out of the closure.
