_: let
  devSession = root: {
    inherit root;
    windows = [
      {
        name = "Agent";
        commands = ["pi"];
      }
      {
        name = "Editor";
        selected = true;
        commands = ["ne"];
      }
    ];
  };
in {
  dotnix = {
    apps.htw.sessions = {
      dotvim = devSession "~/.dotvim";
      hat = devSession "~/Projects/hat";
      hpm = devSession "~/Projects/hpm";
      htw = devSession "~/Projects/htw";
      pi-ext = devSession "~/pi-extensions";
      proxy-rules = devSession "~/Projects/proxy-rules";
      lite-gateway = {
        root = "~/Projects/lite-gateway";
        windows = [
          {
            name = "Agent";
            commands = ["pi"];
          }
          {
            name = "Editor";
            selected = true;
            commands = ["ne"];
          }
          {
            name = "Run";
            commands = ["just run-backend"];
            panes = [
              {
                type = "horizontal";
                commands = ["just run-frontend"];
              }
            ];
          }
        ];
      };
    };

    apps.htw.daemon = {
      bind = "0.0.0.0";
      allow = [
        "192.168.50.0/24"
        "100.64.0.0/10"
        "100.65.0.0/10"
      ];
    };

    nixos-shared-suit = {
      enable = true;
    };
    desktop.neovide.extraSettings.font.size = 22;
    apps.ollama = {
      enable = false;
    };
    apps.socklink.enable = true;
    apps.fish.loginShell = true;
    services.github-runner = {
      enable = false;
    };

    services.tailscale = {
      enable = true;
      extraUpFlags = [
        "--advertise-tags=tag:homeserver"
        "--ssh"
      ];
    };
    services.eternal-terminal = {
      enable = true;
    };
    services.rex = {
      enable = true;
    };
    services.kettu = {
      enable = true;
    };
  };
}
