{
  config,
  pkgs,
  lib,
  dotnix-utils,
  ...
}: let
  cfg = config.dotnix.apps.squirrel;

  oh-my-rime = pkgs.fetchFromGitHub {
    owner = "Mintimate";
    repo = "oh-my-rime";
    rev = "f71b73bf45473920250de715b2d082eca554c7ec";
    hash = "sha256-mZifGT+UM2x6+TqsRFSLPPDSCNWh3wQU3FRRtH+d/kQ=";
  };

  wanxiang-gram = pkgs.fetchurl {
    url = "https://github.com/TwIStOy-contrib/rime-assets/releases/download/v2/wanxiang-lts-zh-hans.gram";
    hash = "sha256-6d3VAbfVNrxeoTRvj5AK5JpxmgW+NJ4KF8sn5xcUPKU=";
  };
in {
  options.dotnix.apps.squirrel = {
    enable = lib.mkEnableOption "Squirrel - Rime for Mac";
  };
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.isDarwin;
        message = "Squirrel only works on macOS";
      }
    ];

    homebrew = {
      casks = ["squirrel-app"];
    };

    home-manager = dotnix-utils.hm.hmConfig {
      home.file = {
        "Library/Rime" = {
          source = oh-my-rime;
          recursive = true;
        };

        "Library/Rime/default.custom.yaml".source = ./custom/default.custom.yaml;
        "Library/Rime/double_pinyin_flypy.custom.yaml".source = ./custom/double_pinyin_flypy.custom.yaml;
        "Library/Rime/squirrel.custom.yaml".source = ./custom/squirrel.custom.yaml;

        "Library/Rime/wanxiang-lts-zh-hans.gram".source = wanxiang-gram;
      };
    };
  };
}
