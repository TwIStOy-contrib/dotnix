{
  config,
  dotnix-constants,
  ...
}: {
  home = {
    username = dotnix-constants.user.name;
    stateVersion = "25.05";
  };

  programs.home-manager.enable = true;

  xdg = {
    enable = true;

    cacheHome = "${config.home.homeDirectory}/.cache";
    configHome = "${config.home.homeDirectory}/.config";
    dataHome = "${config.home.homeDirectory}/.local/share";
    stateHome = "${config.home.homeDirectory}/.local/state";
  };
}
