{
  config,
  pkgs,
  lib,
  dotnix-utils,
  ...
}: let
  cfg = config.dotnix.utils.rime-scheme;

  rime-scheme = pkgs.fetchFromGitHub {
    owner = "Mintimate";
    repo = "oh-my-rime";
    rev = "f71b73bf45473920250de715b2d082eca554c7ec";
    hash = "sha256-mZifGT+UM2x6+TqsRFSLPPDSCNWh3wQU3FRRtH+d/kQ=";
  };
in {
  options.dotnix.utils.rime-scheme = {
    enable = lib.mkEnableOption "Rime Scheme";
  };

  config = lib.mkIf cfg.enable {
    home-manager = dotnix-utils.hm.hmConfig {
      xdg.dataFile.shared-rime-scheme = {
        source = rime-scheme;
        recursive = true;
      };
    };
  };
}
