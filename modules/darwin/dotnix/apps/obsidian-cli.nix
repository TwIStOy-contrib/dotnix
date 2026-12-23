{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.dotnix.apps.obsidian-cli;

  obsidian-cli = pkgs.writeShellScriptBin "obsidian-cli" ''
    exec "/Applications/Obsidian.app/Contents/MacOS/obsidian-cli" "$@"
  '';
in {
  options.dotnix.apps.obsidian-cli = {
    enable = lib.mkEnableOption "Enable module dotnix.apps.obsidian-cli";
  };

  config = lib.mkIf cfg.enable {
    dotnix.hm.packages = [
      obsidian-cli
    ];
  };
}
