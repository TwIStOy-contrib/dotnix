# Vendored frp module

`modules/nixos/frp.nix` is vendored from TwIStOy/nur-packages, originally derived from nixpkgs' `services/networking/frp.nix`, and kept locally for one added option: `configFile`. Upstream only supports `settings`, which is rendered into a world-readable store file; `configFile` lets poi and taihou point frpc at an agenix-managed secret under `/etc`, so the server address and auth token never enter the store.

The module keeps the `services.frp` namespace of the stock module and lists it in `disabledModules`, so the stock module must never be loaded alongside this one.
