{
  pkgs,
  config,
  lib,
  dotnix-utils,
  dotnix-constants,
  dotnix-pkgs,
  ...
}: let
  cfg = config.dotnix.apps.opencode;
  inherit (dotnix-constants) user;
  homeDir = config.users.users."${user.name}".home;
  zAiApiKeyPath = config.age.secrets."z-ai-api-key".path;

  opencodeConfig = {
    "$schema" = "https://opencode.ai/config.json";
    autoupdate = false;
    provider = {
      zai-coding-plan = {
        options = {
          apiKey = "{file:${zAiApiKeyPath}}";
        };
      };
    };
    mcp = {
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

  tuiConfig = {
    "$schema" = "https://opencode.ai/tui.json";
    theme = "catppuccin";
  };

  # fetch claude skills repo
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

    # setup opencode configs
    home-manager = dotnix-utils.hm.hmConfig {
      xdg.configFile."opencode/opencode.json" = {
        text = builtins.toJSON opencodeConfig;
        force = true;
      };

      xdg.configFile."opencode/tui.json" = {
        text = builtins.toJSON tuiConfig;
        force = true;
      };

      home = {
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
