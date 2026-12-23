{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}: let
  cfg = config.dotnix.apps.emacs;
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
in {
  options.dotnix.apps.emacs = {
    enable = lib.mkEnableOption "Enable module dotnix.apps.emacs";
  };

  config = lib.mkIf cfg.enable {
    dotnix.hm.packages = lib.optionals (!isDarwin) [pkgs-unstable.emacs-nox];
  };
}
