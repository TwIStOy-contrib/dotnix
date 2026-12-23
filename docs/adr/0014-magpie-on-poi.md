# magpie on poi

The magpie container publishes its ports on poi's tailscale address (`100.65.0.3`) only, which restricts both ports to the tailnet. The `docker-magpie` service is ordered after and wants `tailscaled.service`, because docker can only publish on the tailscale address once tailscaled has brought up `tailscale0`.

`MAGPIE_WEB_KEY` is supplied through `environmentFiles` from the `magpie-web-key` agenix secret, which is stored in env-file format (`KEY=value`) for that purpose. The `magpie-main-key` secret is the main gateway key for magpie on poi; it is owned by the user for the clients that call the shared gateway.
