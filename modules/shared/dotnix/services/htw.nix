{
  config,
  lib,
  pkgs,
  inputs,
  isDarwin,
  dotnix-utils,
  dotnix-constants,
  ...
}: let
  cfg = config.dotnix.services.htw;
  htw = inputs.htw.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  options.dotnix.services.htw = {
    enable = lib.mkEnableOption "htw agent-sessions daemon";

    package = lib.mkOption {
      type = lib.types.package;
      default = htw;
      defaultText = lib.literalExpression "inputs.htw.packages.\${pkgs.stdenv.hostPlatform.system}.default";
      description = "Package providing the htw binary to run the daemon with.";
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    (lib.optionalAttrs (!isDarwin) {
      users.users.${dotnix-constants.user.name}.linger = true;
    })

    {
      home-manager = dotnix-utils.hm.hmConfig (lib.mkMerge [
        (lib.optionalAttrs (!isDarwin) {
          systemd.user.services.htw = {
            Unit = {
              Description = "htw agent-sessions daemon";
            };
            Service = {
              ExecStart = "${lib.getExe cfg.package} daemon";
              Restart = "always";
              RestartSec = "2s";
            };
            Install = {
              WantedBy = ["default.target"];
            };
          };
        })

        (lib.optionalAttrs isDarwin {
          launchd.agents.htw = {
            enable = true;
            config = {
              ProgramArguments = [(lib.getExe cfg.package) "daemon"];
              RunAtLoad = true;
              KeepAlive = true;
              StandardOutPath = "/tmp/htw.out.log";
              StandardErrorPath = "/tmp/htw.err.log";
            };
          };
        })
      ]);
    }
  ]);
}
