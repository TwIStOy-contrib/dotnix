{
  config,
  lib,
  pkgs,
  dotnix-utils,
  ...
}: let
  cfg = config.dotnix.apps.espanso;

  yamlFormat = pkgs.formats.yaml {};

  dateMatch = trigger: offset: {
    inherit trigger;
    replace = "{{date}}";
    vars = [
      {
        name = "date";
        type = "date";
        params =
          {
            format = "%Y-%m-%d";
          }
          // (lib.optionalAttrs (offset != 0) {inherit offset;});
      }
    ];
  };

  weekdayMatch = name: weekday: {
    trigger = ":${name}";
    replace = "{{date}}";
    vars = [
      {
        name = "date";
        type = "script";
        params.args = [
          "/usr/bin/python3"
          "-c"
          "import datetime, sys; t = datetime.date.today(); print((t - datetime.timedelta(days=t.weekday()) + datetime.timedelta(days=int(sys.argv[1]))).isoformat())"
          (toString weekday)
        ];
      }
    ];
  };

  espansoRoots = [
    ".config/espanso"
    "Library/Application Support/espanso"
  ];

  espansoFiles = {
    "config/default.yml" = {
      yaml = {};
    };

    "config/obsidian.yml" = {
      yaml = {
        filter_class = "md.obsidian";
        extra_includes = ["../match/_obsidian.yml"];
      };
    };

    "match/_obsidian.yml" = {
      yaml = {
        matches =
          [
            (dateMatch ":date" 0)
            (dateMatch ":today" 0)
            (dateMatch ":tomorrow" 86400)
          ]
          ++ (map (wd: weekdayMatch wd.name wd.index) [
            {
              name = "mon";
              index = 0;
            }
            {
              name = "tue";
              index = 1;
            }
            {
              name = "wed";
              index = 2;
            }
            {
              name = "thu";
              index = 3;
            }
            {
              name = "fri";
              index = 4;
            }
          ]);
      };
    };

    "match/base.yml" = {
      yaml = {
        matches = [];
      };
    };
  };

  espansoHomeFiles = lib.concatMapAttrs (root: filesForRoot:
    lib.mapAttrs' (subPath: f:
      lib.nameValuePair "${root}/${subPath}" {
        enable = true;
        source = yamlFormat.generate (baseNameOf subPath) f.yaml;
        force = true;
      })
    filesForRoot) (lib.genAttrs espansoRoots (_: espansoFiles));
in {
  options.dotnix.apps.espanso = {
    enable = lib.mkEnableOption "Enable module dotnix.apps.espanso";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.isDarwin;
        message = "Espanso is currently configured only for macOS in this module";
      }
    ];

    homebrew = {
      casks = ["espanso"];
    };

    home-manager = dotnix-utils.hm.hmConfig {
      home.file = espansoHomeFiles;
    };
  };
}
