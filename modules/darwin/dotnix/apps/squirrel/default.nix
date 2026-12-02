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

  # Wanxiang (万象) language model for Rime. Improves long-sentence accuracy.
  # Ref: https://www.mintimate.cc/zh/guide/languageModel.html
  # Upstream: https://github.com/amzxyz/RIME-LMDG (LTS release)
  # Referenced from double_pinyin_flypy.custom.yaml as `grammar/language`.
  #
  # NOTE: The upstream LTS release is mutable (`isImmutable: false`); its
  # assets get re-uploaded periodically, which changes the content hash and
  # breaks reproducible Nix fetches. We pin to an immutable mirror under
  # TwIStOy-contrib/rime-assets instead. To move to a newer snapshot, create
  # a new immutable release (v3, v4, ...) there and bump both `url` and
  # `hash` — never overwrite an existing versioned release.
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
        # Base oh-my-rime sources, deployed recursively under ~/Library/Rime.
        # Per-file entries below (the *.custom.yaml) are merged on top by
        # home-manager — different `home.file.<key>` keys never collide.
        "Library/Rime" = {
          source = oh-my-rime;
          recursive = true;
        };

        # User overrides. Use the `.custom.yaml` mechanism so the upstream
        # oh-my-rime files stay stock and updates just work.
        # Ref: https://www.mintimate.cc/zh/guide/configurationOverride.html
        "Library/Rime/default.custom.yaml".source = ./custom/default.custom.yaml;
        "Library/Rime/double_pinyin_flypy.custom.yaml".source = ./custom/double_pinyin_flypy.custom.yaml;
        "Library/Rime/squirrel.custom.yaml".source = ./custom/squirrel.custom.yaml;

        # Wanxiang language model. Loaded by double_pinyin_flypy.custom.yaml
        # via `grammar/language: wanxiang-lts-zh-hans`.
        "Library/Rime/wanxiang-lts-zh-hans.gram".source = wanxiang-gram;
      };
    };
  };
}
