# Authenticated flake inputs evaluate as the invoking user

Two inputs need credentials that only the login user holds: the Rex channel at `pkgs.superlogical.com` (HTTP, netrc) and the private `nix-secret` repository (git over ssh). `nix.settings.netrc-file` points at `/etc/nix/netrc`, and the `nix-netrc` agenix secret is therefore owned by the deploy user rather than root: `just` evaluates as a normal user, while the root daemon bypasses file permissions anyway.

For the same reason the NixOS switch recipe runs `nixos-rebuild switch --elevate sudo`: evaluation and the build run as the invoking user so git+ssh inputs use its ssh configuration, and only the activation is elevated.

The Rex input URL, `https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz`, redirects to an immutable per-release URL that `flake.lock` records, so locked evaluations stay stable and `nix flake update rex` moves to the newest snapshot. Downloads need the netrc secret. The input follows `nixpkgs-unstable` because its flake only needs `stdenvNoCC`, `fetchurl` and `patchelf`; that reuses the unstable pin instead of downloading nixpkgs from `channels.nixos.org` during evaluation.
