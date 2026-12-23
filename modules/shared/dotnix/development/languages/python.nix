{
  config,
  pkgs,
  pkgs-unstable,
  lib,
  dotnix-utils,
  ...
}: let
  cfg = config.dotnix.development.languages.python;
in {
  options.dotnix.development.languages.python = {
    enable = lib.mkEnableOption "Enable dev lang python";
  };

  config = lib.mkIf cfg.enable {
    dotnix.hm.packages = with pkgs-unstable; [
      pyright
      uv

      (python3.withPackages (ps:
        with ps; [
          black

          jupyter
          ipython
          pandas
          requests
          pyquery
          pyyaml

          setuptools
          qrcode
          lxml
          psutil
          pip
        ]))
    ];
    home-manager =
      dotnix-utils.hm.hmConfig {
      };
  };
}
