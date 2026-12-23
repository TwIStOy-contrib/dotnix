# Host definitions

deploy-rs activates as `root`. It defaults the deploy `user` to `sshUser` when unset, which runs the activation as hawtian, and `switch-to-configuration` refuses that because it needs root. `sudo -u root` is passwordless on the NIXOS hosts (`wheelNeedsPassword = false`).

The cloud ISO boots into RAM. Its `fileSystems."/"` is a tmpfs placeholder following the `installation-cd-base` pattern, which satisfies the `fileSystems` assertion. The host is not a real machine, only a target for generating an installer ISO.

taihou's tmux development sessions use the two-window layout the old per-file smug YAML configs had: an agent pane plus a selected editor window. `pi` and `ne` resolve from the user profile PATH inside tmux panes.
