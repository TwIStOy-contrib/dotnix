# boring tunnel daemon

boring resolves its config from `$BORING_CONFIG`, falling back to `~/.boring.toml` on macOS and `$XDG_CONFIG_HOME/boring/.boring.toml` on Linux. The path is pinned explicitly so launchd and systemd services and interactive shells always agree on the same file.

With `autoStart` and at least one tunnel, the service runs `daemonSupervised`, the supervised main process for launchd and systemd. It takes over the socket from any stray daemon (spawned by a manual `boring open` or leaked from a previous session), runs the daemon in the background, opens all tunnels once the socket accepts connections, then waits on the daemon so the service manager restarts the whole setup when the daemon dies. `open --all` exits non-zero if any tunnel fails (the network may not be up right after login) and treats already-open tunnels as success, so retrying is idempotent. `BORING_NO_SPAWN` stops the client from spawning its own unsupervised daemon while the supervised one is still starting.

On NixOS the user lingers so the user systemd manager starts at boot and tunnels come up without an active login session. The launchd agent sets `KeepAlive.SuccessfulExit = false`: restart on crash, but stay down after a clean, deliberate exit.
