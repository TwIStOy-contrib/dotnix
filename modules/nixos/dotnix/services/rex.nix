{
  config,
  inputs,
  lib,
  dotnix-constants,
  dotnix-utils,
  ...
}: let
  inherit (dotnix-constants) user;
  cfg = config.dotnix.services.rex;
  serverUrl = "unix:///run/rex/server.sock";
in {
  imports = [inputs.rex.nixosModules.default];

  options.dotnix.services.rex = {
    enable = lib.mkEnableOption "Rex server, superlogical's programmable terminal";
  };

  config = lib.mkIf cfg.enable {
    services.rex = {
      enable = true;
      user = user.name;
      group = "users";
      socketMode = "0600";
      tailscaleServe.enable = true;
      tailnetAllowIdentified = true;
      extraListen = ["tailnet://:7298"];
    };

    environment.sessionVariables.REX_SERVER = serverUrl;

    home-manager = dotnix-utils.hm.hmConfig {
      imports = [inputs.rex.homeManagerModules.default];
      programs.rex.enable = true;
      programs.rex.config = config.dotnix.rex.files."init.lua";

      xdg.configFile."rex/actions/init.lua".text = config.dotnix.rex.files."actions/init.lua";
      xdg.configFile."rex/actions/pi_split.lua".text = config.dotnix.rex.files."actions/pi_split.lua";
      xdg.configFile."rex/actions/swap_next_pane.lua".text = config.dotnix.rex.files."actions/swap_next_pane.lua";

      xdg.configFile."rex/font-fit.lua".text = config.dotnix.rex.files."font-fit.lua";
      programs.fish.interactiveShellInit = ''
        if set -q REX_BIN_DIR
            fish_add_path --path --prepend --move $REX_BIN_DIR
        end
      '';
    };

    environment.interactiveShellInit = ''
      if [ -n "$REX_BIN_DIR" ]; then
        export PATH="$REX_BIN_DIR:$PATH"
      fi
    '';
  };
}
