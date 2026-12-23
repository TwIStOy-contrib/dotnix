{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  dotnix-utils,
  ...
}: let
  cfg = config.dotnix.suits.devops;
in {
  options.dotnix.suits.devops = {
    enable = lib.mkEnableOption "Enable module dotnix.suits.devops";
  };

  config = lib.mkIf cfg.enable {
    home-manager = dotnix-utils.hm.hmConfig {
      home.packages =
        (with pkgs; [
          dive
          kubernetes-helm
          fluxcd
        ])
        ++ (
          with pkgs-unstable; [
            minikube
            kubectx
            kubelogin-oidc
            ncdu
            nh
            witr
          ]
        )
        ++ lib.optionals (!pkgs.stdenv.hostPlatform.isDarwin) [
          pkgs-unstable.squashfsTools
        ];
    };
  };
}
