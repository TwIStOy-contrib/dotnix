# Registry and NIX_PATH point at the flake's nixpkgs

`nix.registry.nixpkgs.flake` makes `nix run nixpkgs#foo` use the same nixpkgs as the flake. `NIX_PATH` is still consulted by many tools, so `/etc/nix/inputs/nixpkgs` holds the same source and `nix.settings.nix-path` is pinned to it. The setting is applied with `lib.mkForce` because NixOS keeps managing `NIX_PATH` itself (NixOS/nix#9574, the `NIX_PATH` tracking issue).
