# espanso

espanso's config directory on macOS depends on the launch context: a LaunchAgent-launched daemon (no `XDG_CONFIG_HOME` in the plist) reads `~/Library/Application Support/espanso`, while a shell-launched one (with `XDG_CONFIG_HOME` set to `~/.config`) reads `~/.config/espanso`. The same file set is stamped into both roots (`espansoHomeFiles`), so behavior does not depend on how the daemon was started. The files are declared as Nix attribute sets and serialized to YAML.

`config/default.yml` is an empty default profile; espanso requires the file to exist. `match/base.yml` is an empty match list that overwrites the sample `base.yml` shipped by the espanso cask; without it the installer's example matches (`:espanso`, `:date`, `:shell`) would still be loaded globally.

`match/_obsidian.yml` holds the Obsidian-only matches. The leading underscore keeps espanso from auto-loading the file globally; it is pulled in only by `config/obsidian.yml` through `extra_includes`, which activates it when the focused app's bundle id is `md.obsidian`. On macOS, `filter_class` matches against the bundle id.

All date triggers expand to `%Y-%m-%d`. `dateMatch` takes the offset in seconds (espanso 2.3 and later; 86400 shifts by one day): `:date` and `:today` expand to today (`:date` is kept for muscle memory) and `:tomorrow` to tomorrow. `weekdayMatch` computes the Monday-first ISO weekday (0 is Monday, 4 is Friday) with the system `python3`, because BSD `date` cannot express "Monday of this week".
