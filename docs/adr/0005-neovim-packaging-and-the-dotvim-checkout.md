# Neovim packaging and the dotvim checkout

Nightly neovim and its plugins come from `neovim-nightly-overlay` and are consumed through two package sets in `modules/mkSystem.nix`. `neovim-pkgs` is the overlay's package set, built against the overlay's pinned nixpkgs to avoid compatibility issues with `pkgs-unstable`, with `doCheck` and `doInstallCheck` disabled on every package that supports `overrideAttrs`; `pkgs-unstable.neovim-unwrapped` gets the same treatment through an overlay. `neovim-nightly-pkgs` is `vimPlugins` from a nixpkgs imported from the overlay's own pinned nixpkgs, not from `pkgs-unstable`: plugins have to be wrapped against the same luajit as the nightly neovim, otherwise home-manager's plugin environment fails with two conflicting `bin/lua` paths once unstable bumps luajit ahead of the overlay pin.

`~/.dotvim`, the TwIStOy/dotvim checkout that `nvim` loads at runtime (`init-dora` in `modules/shared/dotnix/apps/neovim/home.nix`), is not managed by the flake. There is no activation-time clone of an unpinned HEAD, so `nvim` only works on machines where dotvim was cloned manually.

The dotvim flake's default package is exposed to modules as the `dotvim-ne` specialArg. Its `meta.mainProgram` is `ne`, a wrapper that sets `NVIM_APPNAME` and execs the underlying nixvim binary, so yazi, neovide and other launchers can start the editor directly.
