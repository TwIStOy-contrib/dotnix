{
  config,
  lib,
  llm-agents,
  ...
}: let
  cfg = config.dotnix.apps.antigravity-cli;
in {
  options.dotnix.apps.antigravity-cli = {
    enable = lib.mkEnableOption "Enable module dotnix.apps.antigravity-cli";
  };

  config = lib.mkIf cfg.enable {
    dotnix.hm.packages = [
      llm-agents.antigravity-cli
    ];
  };
}
