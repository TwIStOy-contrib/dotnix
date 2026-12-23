# Neovide is launched with `--wsl` to get the local clipboard

- Where: `modules/shared/dotnix/desktop/neovide.nix`, `mkNeovideWrapper` and the final `exec` of `mkNeovideRelayWrapper`.
- Hack: both wrappers append `--wsl` to the neovide command line. `--wsl` is neovide's flag for running inside WSL; setting it makes neovide use the local clipboard instead of the remote one.
- Why it exists: the wrappers run neovide against a remote nvim (through `--neovim-bin` over ssh, or `--server` through the et relay), and the clipboard has to be the Mac's.
- Proper fix: use a supported way of getting the local clipboard in a remote session, or an upstream switch meant for that, and drop the flag. Acceptance: remote sessions copy and paste on the Mac with no `--wsl` on the command line.
