{
  config,
  lib,
  dotnix-utils,
  pkgs,
  pkgs-unstable,
  ...
}: let
  cfg = config.dotnix.apps.lazygit;

  deltaPager = pkgs.writeShellScriptBin "lazygit-delta" ''
    exec delta "--''${TERM_THEME:-dark}" --paging=never "$@"
  '';
in {
  options.dotnix.apps.lazygit = {
    enable = lib.mkEnableOption "Enable module dotnix.apps.lazygit";
  };

  config = lib.mkIf cfg.enable {
    dotnix.hm.packages = [deltaPager];

    home-manager = dotnix-utils.hm.hmConfig {
      programs.lazygit = {
        enable = true;
        package = pkgs-unstable.lazygit;
        settings = {
          gui = {
            mouseEvents = true;
            nerdFontsVersion = "3";
            border = "single";
          };
          notARepository = "skip";
          git = {
            parseEmoji = true;
            autoFetch = true;
            overrideGpg = true;
            commit = {
              signOff = true;
            };
            diffRenderers = [
              {
                command = "lazygit-delta";
              }
              {
                command = "difft --color=always";
                type = "extDiff";
              }
            ];
          };
        };
      };
    };
  };
}
