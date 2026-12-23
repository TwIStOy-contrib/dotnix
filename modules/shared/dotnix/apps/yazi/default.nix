{
  config,
  lib,
  dotnix-utils,
  pkgs-unstable,
  dotvim-ne,
  ...
}: let
  cfg = config.dotnix.apps.yazi;

  editorBin = lib.getExe dotvim-ne;

  textOpenerFiles = [
    "*.c"
    "*.h"
    "*.cpp"
    "*.hpp"
    "*.cc"
    "*.cxx"
    "*.cs"
    "*.go"
    "*.java"
    "*.kt"
    "*.py"
    "*.rb"
    "*.rs"
    "*.scala"
    "*.swift"
    "*.php"
    "*.sql"
    "*.vim"
    "*.lua"
    "*.nim"
    "*.zig"
    "*.js"
    "*.jsx"
    "*.ts"
    "*.tsx"
    "*.html"
    "*.htm"
    "*.css"
    "*.scss"
    "*.sass"
    "*.less"
    "*.md"
    "*.markdown"
    "*.rst"
    "*.tex"
    "*.txt"
    "*.org"
    "*.sh"
    "*.bash"
    "*.zsh"
    "*.fish"
    ".envrc"
    "*.conf"
    "*.ini"
    "*.cfg"
    "*.properties"
    "*.toml"
    "*.yaml"
    "*.yml"
    "*.json"
    "*.jsonc"
    "*.json5"
    "*.xml"
    "Makefile"
    "makefile"
    "GNUmakefile"
    "CMakeLists.txt"
    "*.cmake"
    "Dockerfile"
    "*.dockerfile"
    "justfile"
    "Justfile"
    "*.service"
    "*.timer"
    "*.socket"
    "*.nix"
    "flake.nix"
    "flake.lock"
    "LICENSE"
  ];
  textRules =
    map (file: {
      url = file;
      use = "text";
    })
    textOpenerFiles;
in {
  options.dotnix.apps.yazi = {
    enable = lib.mkEnableOption "Enable module dotnix.apps.yazi";
  };

  config = lib.mkIf cfg.enable {
    home-manager = dotnix-utils.hm.hmConfig {
      programs.yazi = {
        enable = true;
        package = pkgs-unstable.yazi;
        shellWrapperName = "yy";
        enableBashIntegration = true;
        enableFishIntegration = true;

        settings = {
          log.enabled = true;
          opener.text = [
            {
              run = "${editorBin} \"$@\"";
              block = true;
            }
          ];
          open.rules = textRules;
        };

        keymap.mgr.prepend_keymap = [
          {
            on = "l";
            run = "plugin smart-enter";
            desc = "Enter the child directory, or open the file";
          }
        ];

        plugins.smart-enter = ./plugins/smart-enter.yazi;
        initLua = ./init.lua;
      };
    };
  };
}
