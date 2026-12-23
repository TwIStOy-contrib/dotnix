{lib, ...}: {
  options.dotnix.rex.files = lib.mkOption {
    type = lib.types.attrsOf lib.types.lines;
    readOnly = true;
    internal = true;
    default =
      builtins.mapAttrs
      (_: path: builtins.readFile path)
      {
        "init.lua" = ./config/init.lua;
        "actions/init.lua" = ./config/actions/init.lua;
        "actions/pi_split.lua" = ./config/actions/pi_split.lua;
        "actions/swap_next_pane.lua" = ./config/actions/swap_next_pane.lua;
        "font-fit.lua" = ./config/font-fit.lua;
        "display-info.js" = ./config/display-info.js;
        "nvim-mode-listen.lua" = ./config/nvim-mode-listen.lua;
      };
    description = "Rex config files, keyed by path under ~/.config/rex/.";
  };
}
