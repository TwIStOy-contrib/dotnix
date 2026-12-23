# obsidian-cli

The official Obsidian CLI is a redirector bundled inside the Obsidian application; it forwards commands to the running Obsidian GUI process over local IPC, so the GUI app must be running. Obsidian itself is installed through the homebrew cask in `modules/darwin/app.nix`, and this module only puts the bundled binary on PATH.

The module is darwin-only because a headless NIXOS host has no running Obsidian GUI for the redirector to talk to.
