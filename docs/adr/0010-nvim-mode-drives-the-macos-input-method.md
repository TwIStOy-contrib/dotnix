# nvim mode drives the macOS input method

Neovim's mode and session focus are mirrored into Hammerspoon memory so that leaving insert mode switches an active input method (Squirrel, qingjian, ...) to an ASCII layout and entering insert mode restores it.

## Listener

`nvim-mode-listen.lua` (`modules/shared/dotnix/apps/rex/config/`) listens for the OSC 7501 records published by dotvim's `config/rex.nix` (id `nvim/mode`) and pushes them into the hs global `rexNvim`:

- `blocks[block_id] = {mode, state, updated_at, pid, session, server}`, `last = {block, mode, state, updated_at}`, `sessions[session_id] = {focused_block, updated_at}` and `focused`, the most recently focused block.
- Hooks, all optional and called via `pcall` from the pushed chunk: `rexNvimOnMode(block, mode)` after a block's entry is updated, `rexNvimOnGone(block)` after one is removed, and `rexNvimOnFocus(block)` after `rexNvim.focused` changes.

It has to run with `rex do`, not as a client script: it needs `os.getenv` and friends, which the client-script sandbox lacks (no `os`, no `io`, no `rex.exec`). It is normally started by the `rexNvimSup` supervisor in `rex-nvim-im.lua`, an `hs.task` that restarts it and passes `HS_BIN`; manually: `rex do ~/.config/rex/nvim-mode-listen.lua --all`. A second server's stream is read with `rex -S <server> do <this> --all server=<label>`; with two instances both write `rexNvim.focused` and `rexNvim.sessions`, so those have to be namespaced per server before they are relied on in a multi-server setup.

On startup the script reconciles: it reads every session's view and every block's `program_status`, so nvim instances that are already running are seeded into hs. `session.view` from the script's top level needs the stream attached to a session; attaching to any one session unlocks the views of every session and does not narrow what `--all` hears.

Fields interpolated into `hs -c` are validated against `[%w:._+-]` as an injection guard; anything else is skipped and logged. A pane closed with nvim killed outright never sends its clear report, so the `block_closed` handler drops the block as well. The first `hs -c` calls wait for the hs IPC channel: the supervisor starts the script from the hammerspoon `init.lua`, which races hs's own reload, and an early call hits an invalidated message port. The pushed chunk bootstraps the consumer with a `dofile` of `rex-nvim-im.lua` when `rexNvimOnMode` is nil; that only heals a missed reload, since the hammerspoon `init.lua` also dofiles it.

## Switcher

`rex-nvim-im.lua` (`modules/darwin/dotnix/apps/hammerspoon/`) holds the switching semantics, decided 2026-11-06:

- insert to non-insert: when an input method is active, capture it per block and switch to this machine's ASCII layout. Only while Rex is frontmost.
- non-insert to insert: restore the captured source, but only when the current source is still the layout we set, so a manual switch in between is respected.
- first insert with no capture yet, or an ASCII layout already active when leaving insert: leave the input method untouched.

The ASCII layout is discovered from the enabled keyboard layouts and never hardcoded: layout source ids use the `com.apple.keylayout.*` prefix, input methods anything else. `asciiOverride` pins the source id for when discovery must not be used. Per-block state is kept in three tables: the source captured at the last insert exit, the source the switcher set (nil when it is not ours), and the mode seen at the previous hook call.

The listener is kept alive as an `hs.task` supervised from hammerspoon, the Mac's always-on process, so no launchd agent is needed; paths are HOME-derived so the same file works for every user. The task names `/opt/homebrew/bin/hs` explicitly because hs itself runs with launchd's minimal PATH. The hammerspoon module installs both scripts under `~/.hammerspoon/`, and the Rex app module's `nvimImSwitch` option loads the switcher and starts the supervisor, which restarts the listener on exit while the Rex app is up.
