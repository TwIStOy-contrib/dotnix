{...}: {
  dotnix = {
    nixos-shared-suit = {
      enable = true;
    };
    desktop.neovide.extraSettings.font.size = 22;
    apps.ollama = {
      enable = false;
    };
    apps.socklink.enable = true;
    apps.fish.loginShell = true;
    services.tailscale = {
      enable = true;
      extraUpFlags = [
        "--advertise-tags=tag:homeserver"
        "--ssh"
        "--accept-dns=false"
      ];
    };
    services.eternal-terminal = {
      enable = true;
    };
    services.rex = {
      enable = true;
    };
  };
}
