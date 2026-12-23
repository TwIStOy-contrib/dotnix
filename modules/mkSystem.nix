{
  self,
  inputs,
  nix-darwin,
  nixpkgs,
  home-manager,
  agenix,
  dotnixConstants,
  buildDotnixUtils,
  buildDotnixPkgs,
  vscode-server,
  ...
}: let
  inherit (nixpkgs.lib.strings) hasSuffix;

  sharedModule = import ./shared;
  nixosModule = import ./nixos;
  darwinModule = import ./darwin;

  darwinModules = [
    home-manager.darwinModules.home-manager
    agenix.darwinModules.default
    darwinModule
  ];
  nixosModules = [
    home-manager.nixosModules.home-manager
    agenix.nixosModules.default
    vscode-server.nixosModules.default
    nixosModule
  ];
  buildPlatformModules = system:
    [sharedModule]
    ++ (
      if (hasSuffix "darwin" system)
      then darwinModules
      else nixosModules
    );
in
  {
    system,
    env ? "default",
  }: let
    pkgs-unstable = import inputs.nixpkgs-unstable {
      inherit system;
      config.allowUnfree = true;
      overlays = [
        (_: prev: {
          neovim-unwrapped = prev.neovim-unwrapped.overrideAttrs (_: {
            doCheck = false;
            doInstallCheck = false;
          });
        })
      ];
    };
    neovim-pkgs =
      builtins.mapAttrs
      (_: pkg:
        if pkg ? overrideAttrs
        then
          pkg.overrideAttrs
          (_: {
            doCheck = false;
            doInstallCheck = false;
          })
        else pkg)
      inputs.neovim-nightly-overlay.packages.${system};
    neovim-nightly-pkgs = import inputs.neovim-nightly-overlay.inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
    isDarwin = hasSuffix "darwin" system;
    mkSystemImpl =
      if isDarwin
      then nix-darwin.lib.darwinSystem
      else nixpkgs.lib.nixosSystem;
    platModules = buildPlatformModules system;
    dotnix-constants = dotnixConstants.varsFor env;
    llm-agents = inputs.llm-agents.packages.${system};
    dotnix-utils = buildDotnixUtils {
      inherit inputs dotnix-constants;
    };
    dotvim-ne = inputs.dotvim.packages.${system}.default;
    dotnix-pkgs = buildDotnixPkgs {
      inherit pkgs-unstable llm-agents dotvim-ne;
    };
  in
    {
      modules,
      home-modules,
    }: let
      specialArgs = {
        inherit dotnix-constants dotnix-utils dotnix-pkgs dotvim-ne;
        inherit pkgs-unstable;
        inherit neovim-pkgs neovim-nightly-pkgs;
        inherit llm-agents;
        inherit (inputs) nur-hawtian;
        inherit (inputs) secrets-hawtian;
        inherit self;
        inherit inputs;
        inherit isDarwin;
      };
    in
      mkSystemImpl {
        inherit system specialArgs;

        modules =
          platModules
          ++ modules
          ++ [
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;

                extraSpecialArgs = specialArgs;
                users."${dotnix-constants.user.name}" = {
                  imports =
                    [
                      ./home
                    ]
                    ++ home-modules;
                };
              };
            }
          ];
      }
