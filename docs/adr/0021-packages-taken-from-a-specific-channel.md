# Packages taken from a specific channel

`pkgs` is the stable nixos-26.11 set and `pkgs-unstable` follows `nixos-unstable-small`. A few packages are pinned to one of them for a concrete reason:

- lazygit comes from `pkgs-unstable`, the same channel as the lazygit bundled in `ne` (dotvim's toggleterm and snacks integration). lazygit shows a hardcoded "Breaking Changes" popup whenever its running version is newer than the `lastversion` recorded in `state.yml`; when the two sources drift (stable 0.56.x against unstable 0.6x), every switch between `lg` and `ne` re-triggers it. Both channels land above the latest breaking-change entry (0.62.0), so aligning them removes the popup for good (see `showBreakingChangesMessage()` in lazygit's `pkg/gui/gui.go`).
- codex comes from the `llm-agents` flake rather than `nixpkgs-unstable`: the nixpkgs-unstable build is rebuilt from source on every pin bump and has been breaking on darwin with missing system libraries.
- `angrr` is taken from stable `pkgs` because it is only packaged there, not in `pkgs-unstable`.
- The term suit pulls `ffmpeg-full` from `pkgs-unstable`. On nixos-26.11, `ffmpeg-full -> whisper-cpp -> llama-cpp 1.0.0` fails `test-quant-type-selection` on darwin (a stale Qwen3.6-27B snapshot: `MXFP4_MOE` listed 498, matched 306); `nixos-unstable-small` ships llama-cpp 1.1.0 with that snapshot regenerated.
