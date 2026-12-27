{
  config,
  lib,
  dotnix-utils,
  inputs,
  pkgs,
  pkgs-unstable,
  ...
}: let
  inherit (dotnix-utils) enabled enableModules;
  cfg = config.dotnix.suits.development;
in {
  options.dotnix.suits.development = {
    enable = lib.mkEnableOption "Enable module dotnix.suits.development";
  };

  config = lib.mkIf cfg.enable {
    dotnix = {
      apps = enableModules [
        "antigravity-cli"
        "atuin"
        "bat"
        "direnv"
        "gh"
        "git"
        "lazygit"
        "difftastic"
        "emacs"

        "claude-code-router"
        "codex"
        "hat"
        "herdr"
        "htw"
        "hunk"
        "opencode"
        "openviking"
        "pi"
        "todoist"
      ];

      services.htw = enabled;

      development = {
        build-tools = {
          enable = true;
          unstable = [
            "cmake"
            "just"
          ];
        };
        ai-tools = {
          enable = true;
        };
        languages = {
          all = enabled;
        };
      };

      hm.packages =
        (with pkgs; [
          rsync
          man-pages
          angrr
        ])
        ++ (with pkgs-unstable; [
          net-tools
          eternal-terminal
        ])
        ++ (with inputs.dotvim.packages.${pkgs.stdenv.hostPlatform.system}; [
          default
        ]);
    };

    home-manager =
      dotnix-utils.hm.hmConfig {
      };
  };
}
