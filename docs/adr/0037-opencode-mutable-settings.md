# OpenCode mutable settings

OpenCode server settings are merged into the writable `~/.config/opencode/opencode.json` during Home Manager activation with `lib.hm.generators.mkImpureConfigMerger`. Declared values, including arrays, take precedence; undeclared values owned by OpenCode or the user survive activation. Removing a declaration does not remove the corresponding value from an existing file. Invalid existing JSON, store-backed symlinks, and concurrent changes fail activation instead of being overwritten.

The upstream `programs.opencode.mutableSettings` option remains enabled for CLI settings, but its `OPENCODE_CONFIG` server-settings layer is not used. A long-running shared OpenCode service can retain an old launch environment and miss a new `home-manager.json` layer. The standard `opencode.json` path is discovered without depending on environment propagation into that service.
