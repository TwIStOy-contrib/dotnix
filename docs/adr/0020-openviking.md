# OpenViking

The OpenViking CLI (`lib/pkgs/openviking-cli.nix`) is taken from the npm package: it is a thin Node wrapper whose per-platform tarballs (`@openviking/cli-<platform>`) each carry one statically linked `bin/ov`, so no Node runtime is packaged.

`dotnix.apps.openviking` does not keep a second copy of the credential. agenix owns the API key secret (the one named by `apiKeySecret`; `modules/shared/secrets.nix` declares `openviking-cloud-user-key`, the user key for the cloud plan), and an activation script derives the connection file that the OpenViking CLI and plugins read from it, creating `~/.openviking` with mode 700, only when the secret is readable.
