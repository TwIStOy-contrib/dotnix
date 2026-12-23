# Flake inputs that do not follow the main nixpkgs

`hunk` follows the stable `nixpkgs`. Its `package.nix` sets `dontFixup = true`, so the bun-compiled binary keeps the interpreter of the glibc it was built against; built against unstable (glibc 2.42) and run on stable (2.40), the loader and libc mismatch and the binary segfaults. Building it against the same nixpkgs the system uses keeps them equal.

`neovim-nightly-overlay` deliberately does not follow `nixpkgs-unstable`: the overlay needs its own pinned nixpkgs to stay compatible with the neovim build it publishes (ADR 0005 describes how modules consume it).

`nur-hawtian` is an input for one package, `rime-ls`: the nixpkgs `rime-ls` does not support `aarch64-darwin`. It follows `nixpkgs-unstable` and `flake-utils`.
