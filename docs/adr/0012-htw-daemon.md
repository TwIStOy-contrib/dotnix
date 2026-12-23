# htw daemon

`dotnix.apps.htw` writes `~/.config/htw/config.toml` with nixpkgs' TOML generator. The generator cannot serialize `null`, while htw's loader treats an absent key like an unset one, so `dropNulls` removes null-valued keys recursively instead of failing the build. The `[daemon]` table is emitted only when the settings deviate from htw's defaults: port 7482, bind 127.0.0.1, loopback-only allowlist.

`dotnix.services.htw` runs `htw daemon` as the login user on both platforms, because the producers (agent hooks) and the consumers (the `htw agents` dashboard) all run as that user and the daemon's config lives in `~/.config/htw`: a systemd user service on NixOS and a home-manager launchd agent on macOS. No `--port` or `--bind` flags are passed; the daemon resolves them from the `[daemon]` table. On NixOS the user lingers so the user systemd manager starts at boot and the daemon runs without an active login session. `Restart = always` rather than `on-failure`, because a graceful stop exits 0, which `on-failure` would not restart.

On taihou, `dotnix.apps.htw.daemon` turns it into the central agent-sessions daemon: it binds `0.0.0.0` and admits producers from the LAN (`192.168.50.0/24`) and the tailnet (`100.64.0.0/10`, `100.65.0.0/10`). Loopback is always allowed and the port stays htw's default 7482. The daemon is enabled through `dotnix.suits.development`.
