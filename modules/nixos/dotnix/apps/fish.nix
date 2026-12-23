{
  config,
  lib,
  pkgs-unstable,
  dotnix-constants,
  ...
}: let
  cfg = config.dotnix.apps.fish;
  fishPkg = pkgs-unstable.fish;
in {
  config = lib.mkIf (cfg.enable && cfg.loginShell) {
    programs.fish = {
      enable = true;
      package = fishPkg;
      generateCompletions = false;
    };
    users.users."${dotnix-constants.user.name}".shell = fishPkg;
  };
}
