# Rex servers and clients

Rex (https://superlogical.com/rex) is deployed in two forms that share one portable set of config files: taihou runs the system server (`modules/nixos/dotnix/services/rex.nix`) and the macOS hosts run the app's local bundled server (`modules/darwin/dotnix/apps/rex`). The server reads `init.lua` from `$XDG_CONFIG_HOME/rex`, so every server that owns a socket needs the same files. They are exposed as `dotnix.rex.files` and contain no host-specific paths, which also lets `rex-sync` copy them to machines this repository does not manage. `display-info.js` and `nvim-mode-listen.lua` are macOS-only (ADR 0010); Linux installs `font-fit.lua` alone and accepts display metadata handed over by the Mac. Apply changes with `rex config check && rex config reload` on the machine that owns the server: reload is refused over remote connections.

## taihou system server

The server runs as the real user account with group `users` rather than the synthetic `rex` system user, so Mac-app sessions get hawtian's HOME and environment; `/var/lib/rex` is a systemd `StateDirectory` and is chowned automatically on switch. The socket is `0600`, since its owner is now that user and no group access is needed.

Remote access for the macOS app goes through Tailscale Serve: HTTPS with identity forwarding and no firewall ports. The host must be enrolled on a tailnet with HTTPS certificates available. taihou is a tagged node (`tag:homeserver`), which has no owner identity, so owner-only admission would admit nobody and identified tailnet users are admitted instead (`tailnetAllowIdentified`). Tailscale Serve cannot forward the identity of tagged callers, so the tagged Macs connect through a direct tailnet listener, `extraListen = ["tailnet://:7298"]`, which tailscaled identifies itself with no TLS or SNI needed (WireGuard encrypts the transport; vendor pattern from the extraListen docs). Clients use `taihou.li-rankine.ts.net:7298`, never the bare tailnet IP over the Serve port: without SNI the TLS handshake fails.

`REX_SERVER` points local `rex` commands at the system server by default; without it the CLI auto-spawns a personal server with its own sessions. `rex server status` and `rex server stop` always manage the personal server and ignore the variable. The action files that `init.lua` requires are installed beside the `init.lua` the vendor home-manager module installs, and `font-fit.lua` is installed on the server too: remote font actions need it, and the Mac's `rex-font-fit` can run it against this server without a display helper on Linux.

Home-manager's fish rewrites PATH on startup and can push the server's own `rex` binary behind the system one inside Rex terminals, so fish and the interactive bash and zsh init prepend `$REX_BIN_DIR` when it is set.

## macOS app

The app itself (Rex Beta) is installed manually; there is no homebrew cask. The module writes GUI preferences to the `com.superlogical.rex` UserDefaults domain, GUI shortcut overrides in Application Support, and `init.lua` for the local bundled server (socket in `~/Library/Application Support/rex/server.sock`). App-owned keys must not be declared, or activation fights the app: `RexSync.servers`, `Workspace.lastFocusedSession`, `Workspace.programActivitySeen`, `rex.local-server.cached-route.v1`, `rex.sync.hosts-migrated.v1`, `Workspace.tabIconCount`, `rex.server.*`, `NSWindow Frame*`, `NSStatusItem*`, `Onboarding.*` and `SU*` (the Sparkle updater).

Commands launched by Rex use absolute paths (`/etc/profiles/per-user/<user>/bin`, `$HOME/.config`, `$HOME/.hammerspoon`) because the bundled server's PATH may lack the home-manager profile. The CLI is the app-bundled one under `RexServer/Versions/Current`, an app-maintained symlink; darwin has no home-manager `rex`.

The font family and size follow `dotnix.desktop.terminal` so Rex stays in sync with ghostty, kitty and neovide. The family string must match the installed font's family name exactly, the font `modules/darwin/font.nix` installs. `shortcuts.json` is written with `force = true` because it replaces a file the GUI had written.

The shared `init.lua` binds `cmd+r` as the prefix for Rex commands (`cmd+r>cmd+p` opens `pi_split`). That action starts `fish -l -c "exec pi"` so the login shell of the machine running the terminal resolves fish and pi, instead of embedding another machine's paths.

Font fitting is a standalone script, not a config action: run it where the Mac client is with `rex-font-fit`, or on a synced host with `rex do ~/.config/rex/font-fit.lua [client=<id|label>] [session=<id>] [dry_run=true]`. A remote invocation must supply the display metadata (`client_id`, `width_pt`, `height_pt`, `default_font_pt`, ...) through `--args`.
