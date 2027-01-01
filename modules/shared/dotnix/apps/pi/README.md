# Pi settings

When `dotnix.apps.pi.enable` is true, Home Manager merges the declared settings into the writable `$HOME/.pi/agent/settings.json` during activation:

- `retry.maxRetries = 100`
- `tuiMode = "fullscreen"`
- `terminal.showTerminalProgress = true`
- `enableInstallTelemetry = false`
- `defaultProjectTrust = "always"`
- `hideThinkingBlock = true`

Declared values are restored on every activation. Pi continues to own undeclared fields such as theme, model selection, thinking levels, packages, and changelog bookkeeping. Stop Pi before activation to avoid concurrent writes.

The app keeps using the existing wrapped Pi package; the Home Manager module only manages configuration.
