_: let
  hostname = "poi";
in {
  networking = {
    hostName = hostname;
    networkmanager.enable = true;
    proxy.default = "http://127.0.0.1:7893";
  };

  systemd.network.wait-online.enable = false;
  systemd.services.NetworkManager-wait-online.enable = false;

  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    initrd.systemd.network.wait-online.enable = false;
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  system.stateVersion = "25.05";
}
