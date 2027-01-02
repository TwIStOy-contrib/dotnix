{
  pkgs,
  config,
  lib,
  dotnix-utils,
  dotnix-constants,
  dotnix-pkgs,
  inputs,
  ...
}: let
  cfg = config.dotnix.apps.opencode;
  hm-lib = inputs.home-manager.lib.hm;
  inherit (dotnix-constants) user;
  homeDir = config.users.users."${user.name}".home;
  zAiApiKeyPath = config.age.secrets."z-ai-api-key".path;
  jsonFormat = pkgs.formats.json {};

  opencodeConfig = {
    "$schema" = "https://opencode.ai/config.json";
    update = "disable";
    plugins = lib.optional config.dotnix.apps.openviking.enable "@openviking/opencode-plugin@2026.12.31";
    providers = {
      zai-coding-plan = {
        settings = {
          apiKey = "{file:${zAiApiKeyPath}}";
        };
      };
    };
    mcp = {
      servers = {
        web-search-prime = {
          type = "remote";
          url = "https://api.z.ai/api/mcp/web_search_prime/mcp";
          headers = {
            Authorization = "Bearer {file:${zAiApiKeyPath}}";
          };
        };
        web-reader = {
          type = "remote";
          url = "https://api.z.ai/api/mcp/web_reader/mcp";
          headers = {
            Authorization = "Bearer {file:${zAiApiKeyPath}}";
          };
        };
      };
    };
  };

  claudeSkills = pkgs.fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = "e4bb5d960d87126ff3b3a8af1a104b7db67560ba";
    sha256 = "sha256-Gr9LatjawHHK9uKpoclWoiDHZ0NTpP3/4Pmeatl8p/Q=";
  };

  inherit (dotnix-pkgs.wrapped-programs) opencode;
in {
  options.dotnix.apps.opencode = {
    enable = lib.mkEnableOption "Enable module dotnix.apps.opencode";
  };

  config = lib.mkIf cfg.enable {
    dotnix.hm.packages = [
      opencode
    ];

    home-manager = dotnix-utils.hm.hmConfig {
      programs.opencode = {
        enable = true;
        package = null;
        mutableSettings = true;
        cli.theme.name = "catppuccin";
      };

      home = {
        activation.opencodeMutableSettings = hm-lib.dag.entryAfter ["linkGeneration"] (
          hm-lib.generators.mkImpureConfigMerger {
            inherit pkgs;
            format = "json";
            empty = "{}";
            jqOperation = "$dynamic * $static";
            path = "${homeDir}/.config/opencode/opencode.json";
            staticSettings = jsonFormat.generate "opencode.json" opencodeConfig;
            mode = "600";
          }
        );

        file = {
          "${homeDir}/.opencode/scripts" = {
            source = ./scripts;
            recursive = true;
            force = true;
          };
          "${homeDir}/.opencode/command" = {
            source = ./command;
            recursive = true;
            force = true;
          };
          "${homeDir}/.opencode/skill/skill-creator" = {
            source = "${claudeSkills}/skills/skill-creator";
            recursive = true;
            force = true;
          };
        };
      };
    };
  };
}
