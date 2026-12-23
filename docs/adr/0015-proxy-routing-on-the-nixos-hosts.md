# Proxy routing on the NIXOS hosts

mihomo's config (subscription url and token, web UI secret) lives in the `mihomo-config` agenix secret and is never placed in the nix store; `services.mihomo.configFile` points at it.

The `services.mihomo` module hands the secret to the daemon through systemd's `LoadCredential`, which snapshots the file when the unit starts, while `configFile` is the constant `/run/agenix/mihomo-config` path. Re-encrypting the secret therefore changes nothing systemd can see, and the daemon keeps serving the config it read at its start. The activation script `mihomo-config-change` (enabled by `restartOnConfigChange`, ordered after `agenix`) compares the credential the daemon actually loaded with the freshly decrypted secret and restarts the daemon only when the bytes differ.

Host traffic reaches GitHub through that local proxy. taihou routes git http(s) traffic and GitHub ssh through the mihomo mixed port (`127.0.0.1:7893`) in its git and ssh settings. poi routes GitHub ssh through the LAN proxy at the same port in its ssh settings, with netcat as a SOCKS 5 `ProxyCommand`.
