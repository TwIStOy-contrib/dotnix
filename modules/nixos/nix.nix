{
  lib,
  inputs,
  ...
}: {
  nix.registry.nixpkgs.flake = inputs.nixpkgs;

  environment.etc."nix/inputs/nixpkgs".source = "${inputs.nixpkgs}";
  nix.settings.nix-path = lib.mkForce "nixpkgs=/etc/nix/inputs/nixpkgs";
}
