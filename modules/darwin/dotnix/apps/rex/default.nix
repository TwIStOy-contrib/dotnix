{
  config,
  lib,
  pkgs,
  dotnix-constants,
  dotnix-utils,
  ...
}: let
  cfg = config.dotnix.apps.rex;
  terminal = config.dotnix.desktop.terminal;
  inherit (dotnix-constants) user;
  homeDir = config.users.users."${user.name}".home;
  rexAppSupportDir = "Library/Application Support/com.superlogical.rex";
  hmProfileBin = "/etc/profiles/per-user/${user.name}/bin";
  hmConfigDir = "${homeDir}/.config";
  hsConfigDir = "${homeDir}/.hammerspoon";
  rexFiles = config.dotnix.rex.files;
  rexBin = "${homeDir}/${rexAppSupportDir}/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex";
  rexServer = "unix://${homeDir}/Library/Application%20Support/rex/server.sock";
in {
  options.dotnix.apps.rex = {
    enable = lib.mkEnableOption "Rex terminal GUI preferences";

    fontFitOnFocus = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Remember the display's font size on native-window focus and fit the active Rex pane on selection changes, using Hammerspoon.";
    };

    dark-theme = lib.mkOption {
      type = lib.types.str;
      default = "ink-meridian";
      description = ''
        Theme ID used when the system is in dark mode.
      '';
    };

    light-theme = lib.mkOption {
      type = lib.types.str;
      default = "porcelain-morning";
      description = ''
        Theme ID used when the system is in light mode.
      '';
    };

    pane-density = lib.mkOption {
      type = lib.types.str;
      default = "comfortable";
      description = ''
        Spacing of panes in the workspace. One of the densities offered by
        the Rex settings UI (e.g. comfortable, compact).
      '';
    };

    tab-style = lib.mkOption {
      type = lib.types.str;
      default = "horizontal";
      description = ''
        Tab bar style (e.g. horizontal, vertical).
      '';
    };

    sidebar-position = lib.mkOption {
      type = lib.types.str;
      default = "left";
      description = ''
        Which side the sidebar sits on (left, right).
      '';
    };

    nvimImSwitch = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Switch the macOS input method with the focused Rex nvim pane's mode:
        capture the input method when leaving insert and force the ASCII
        layout, restore it when entering insert again. Input methods are
        discovered at runtime; nothing is hardcoded per machine.
      '';
    };

    extra-settings = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = {};
      description = ''
        Extra com.superlogical.rex defaults merged over the managed set.
        Use for keys this module does not model. Don't put app-owned keys
        here (see the note at the top of this file).
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    dotnix.apps.hammerspoon = lib.mkMerge [
      (lib.mkIf cfg.fontFitOnFocus {
        enable = true;
        extraConfig = ''
          rexFontFit = dofile(${builtins.toJSON "${hsConfigDir}/focus-font-fit.lua"}).start({
            rex = ${builtins.toJSON rexBin},
            server = ${builtins.toJSON rexServer},
            script = ${builtins.toJSON "${hmConfigDir}/rex/font-fit.lua"},
            onFocus = ${lib.boolToString cfg.fontFitOnFocus},
          })
        '';
      })
      (lib.mkIf cfg.nvimImSwitch {
        enable = true;
        extraConfig = ''
          dofile(${builtins.toJSON "${hsConfigDir}/rex-nvim-im.lua"})
          rexNvimSup.start()
        '';
      })
    ];

    dotnix.hm.packages = [
      (pkgs.writeShellScriptBin "rex-font-fit" ''
        exec ${lib.escapeShellArg rexBin} do ${lib.escapeShellArg "${hmConfigDir}/rex/font-fit.lua"} "$@"
      '')
      (pkgs.writeShellScriptBin "rex-sync" (builtins.readFile ./scripts/rex-sync.sh))
    ];

    system.defaults.CustomUserPreferences."com.superlogical.rex" =
      {
        "Workspace.terminalFontName" = terminal.font-family;
        "Workspace.terminalFontPointSize" = terminal.font-size;
        "Workspace.terminalFontSmoothing" = true;
        "Workspace.terminalCursorStyle" = "block";
        "Workspace.darkThemeID" = cfg.dark-theme;
        "Workspace.lightThemeID" = cfg.light-theme;
        "Workspace.paneDensity" = cfg.pane-density;
        "Workspace.tabStyle" = cfg.tab-style;
        "Workspace.sidebarPosition" = cfg.sidebar-position;
        "Workspace.terminalCopyOnSelect" = false;
        "Workspace.terminalCopyAnimation" = true;
        "Workspace.terminalUsesDisplayP3" = true;
        "Workspace.terminalSmoothScrolling" = true;
        "Workspace.terminalFallbackFontNames" = ["icomoon"];
        "Workspace.terminalStartupCommand" = "${hmProfileBin}/fish";
        "Workspace.inactivePaneFadeMode" = "both";
        "Workspace.usesStandardInactiveWindowPaneStyles" = true;
        "Workspace.tabIconTintMode" = "off";
        "Workspace.notificationPosition" = "bottom-right";
        "rex.client.remoteControl" = true;
      }
      // cfg.extra-settings;

    home-manager = dotnix-utils.hm.hmConfig {
      home.file."${rexAppSupportDir}/Shortcuts/shortcuts.json" = {
        force = true;
        text = builtins.toJSON {
          version = 1;
          migrations = ["bracket-characters"];
          layer = {
            name = "settings";
            bindings = [
              {
                action = "client.tab.new";
                keys = ["cmd+n"];
                source = "settings";
              }
            ];
            removals = [
              {
                action = "client.window.new";
                keys = ["cmd+n"];
              }
            ];
          };
        };
      };

      xdg.configFile."rex/init.lua" = {
        text = rexFiles."init.lua";
        force = true;
      };
      xdg.configFile."rex/actions/init.lua".text = rexFiles."actions/init.lua";
      xdg.configFile."rex/actions/pi_split.lua".text = rexFiles."actions/pi_split.lua";
      xdg.configFile."rex/actions/swap_next_pane.lua".text = rexFiles."actions/swap_next_pane.lua";
      xdg.configFile."rex/font-fit.lua".text = rexFiles."font-fit.lua";
      xdg.configFile."rex/display-info.js".text = rexFiles."display-info.js";
      xdg.configFile."rex/nvim-mode-listen.lua" = {
        text = rexFiles."nvim-mode-listen.lua";
        force = true;
      };
    };
  };
}
