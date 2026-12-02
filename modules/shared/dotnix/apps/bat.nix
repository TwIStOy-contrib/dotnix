{
  config,
  lib,
  dotnix-utils,
  ...
}: let
  cfg = config.dotnix.apps.bat;
in {
  options.dotnix.apps.bat = {
    enable = lib.mkEnableOption "Enable module dotnix.apps.bat";
  };

  config = lib.mkIf cfg.enable {
    home-manager = dotnix-utils.hm.hmConfig {
      programs.bat = {
        enable = true;
        config = {
          pager = "less -FR";
          # bat natively picks between theme-dark/theme-light by querying the
          # terminal's background color (OSC 11) on every invocation.
          theme = "auto";
          theme-dark = "catppuccin-mocha";
          theme-light = "catppuccin-latte";
          map-syntax = [
            "**/flake.lock:JSON"
          ];
        };
        themes = let
          rev = "6810349b28055dce54076712fc05fc68da4b8ec0";
        in {
          catppuccin-mocha = {
            src = builtins.fetchurl {
              name = "bat-theme-catppuccin-mocha";
              url = "https://raw.githubusercontent.com/catppuccin/bat/${rev}/themes/Catppuccin%20Mocha.tmTheme";
              sha256 = "sha256-OVVm8IzrMBuTa5HAd2kO+U9662UbEhVT8gHJnCvUqnc=";
            };
          };
          catppuccin-latte = {
            src = builtins.fetchurl {
              name = "bat-theme-catppuccin-latte";
              url = "https://raw.githubusercontent.com/catppuccin/bat/${rev}/themes/Catppuccin%20Latte.tmTheme";
              sha256 = "sha256-ot22W/z3MogC7kdw0eNO9Ak6IP1cMAvjE4yZ+KRe1cs=";
            };
          };
        };
      };
    };
  };
}
