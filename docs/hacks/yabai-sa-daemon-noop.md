# The yabai-sa launchd daemon is replaced by a no-op

- Where: `modules/darwin/dotnix/apps/yabai/default.nix`, `launchd.daemons.yabai-sa.script` is forced to `echo "skip it"`.
- Hack: nix-darwin's yabai module defines the `yabai-sa` daemon, whose script runs `yabai --load-sa` at boot. This repository overrides that internal definition with a script that does nothing, while keeping `services.yabai.enableScriptingAddition = true` (which also writes the sudoers rule) and loading the scripting addition from `yabairc` with `sudo yabai --load-sa` instead.
- Why it exists: the only rationale left in the code was a link to koekeishiya/yabai#1287 (get rid of the separate binaries for the scripting addition install step, closed).
- Proper fix: let nix-darwin's module load the scripting addition as designed (drop the override), or stop enabling it and load it from `yabairc` alone, so no `mkForce` reaches into another module's internals. Acceptance: no override of `launchd.daemons.yabai-sa`, and the scripting addition still works after a reboot.
