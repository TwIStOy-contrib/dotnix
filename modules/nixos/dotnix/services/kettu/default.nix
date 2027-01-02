{
  config,
  lib,
  pkgs,
  dotnix-constants,
  ...
}: let
  inherit (dotnix-constants) user;
  cfg = config.dotnix.services.kettu;
  dataDir = "/var/lib/kettu";
  homeDir = config.users.users.${user.name}.home;
  servicePath = lib.concatStringsSep ":" [
    "${cfg.package}/bin"
    "/etc/profiles/per-user/${user.name}/bin"
    "/run/current-system/sw/bin"
    "/run/wrappers/bin"
    "/usr/bin"
    "/bin"
  ];
in {
  options.dotnix.services.kettu = {
    enable = lib.mkEnableOption "Kettu headless daemon";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./package.nix {};
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = "Kettu daemon package to run.";
    };
  };

  config = lib.mkIf cfg.enable {
    dotnix.hm.packages = [cfg.package];

    environment.sessionVariables.KETTU_DAEMON_DATA = dataDir;

    systemd.services.kettu = {
      description = "Kettu daemon";
      wantedBy = ["multi-user.target"];
      wants = ["network-online.target"];
      after = ["network-online.target"];

      environment = {
        KETTU_DAEMON_DATA = dataDir;
        KETTU_DAEMON_SERVICE = "1";
        HOME = homeDir;
        PATH = lib.mkForce servicePath;
      };

      serviceConfig = {
        Type = "simple";
        ExecStart = "${lib.getExe cfg.package} run";
        User = user.name;
        Group = config.users.users.${user.name}.group;
        WorkingDirectory = homeDir;
        StateDirectory = "kettu";
        StateDirectoryMode = "0700";
        Restart = "always";
        RestartSec = "2";
        KillMode = "mixed";
        OOMPolicy = "continue";
        TimeoutStopSec = "45";
      };
    };
  };
}
