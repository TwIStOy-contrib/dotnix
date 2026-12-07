{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  nur-hawtian,
  dotnix-utils,
  ...
}: let
  inherit (dotnix-utils) enableModules;
  cfg = config.dotnix.suits.term;
in {
  options.dotnix.suits.term = {
    enable = lib.mkEnableOption "Enable module dotnix.suits.term";
  };

  config = lib.mkIf cfg.enable {
    dotnix = {
      apps = enableModules [
        "eza"
        "fish"
        "neovim"
        "starship"
        "tealdeer"
        "tmux"
        "yazi"
        "zoxide"
      ];

      utils = enableModules [
        "rime-scheme"
      ];

      hm.packages = let
        stablePkgs = with pkgs; [
          fastfetch
          xdg-utils

          # decompress
          zip
          xz
          unzip
          p7zip

          # common tools
          delta
          (ripgrep.override {withPCRE2 = true;})
          hyperfine
          fd
          skim
          btop
          tokei
          ydict
          wget
          dig
          expect
          gnugrep
          gnused
          gawk
          jq
          yq-go

          xclip
          fswatch
        ];
        # nixos-26.11 ffmpeg-full -> whisper-cpp -> llama-cpp 1.0.0 fails
        # test-quant-type-selection on darwin (stale Qwen3.6-27B snapshot:
        # MXFP4_MOE listed 498, matched 306). nixos-unstable-small ships
        # llama-cpp 1.1.0 with that snapshot regenerated.
        unstablePkgs = with pkgs-unstable; [
          curl
          grpcurl
          jc
          ffmpeg-full
        ];
        nurPackages = [nur-hawtian.packages.${pkgs.stdenv.hostPlatform.system}.rime-ls];
      in
        stablePkgs ++ unstablePkgs ++ nurPackages;
    };

    home-manager = dotnix-utils.hm.hmConfig {
      programs.nix-index.enable = true;
    };
  };
}
