# `dotnix.desktop.neovide.skipPackage` does nothing

- Where: `modules/shared/dotnix/desktop/neovide.nix` (the option) and `modules/shared/dotnix/suits/desktop.nix` (`skipPackage = true`).
- Hack: the option is declared and set by the desktop suit, but no configuration reads it. Package installation is decided by `dotnix.desktop.neovide.package` alone.
- Why it exists: it was added to skip installing the neovide package while NixOS/nixpkgs#290611 (a neovide build failure on x86_64-darwin) made it unbuildable, with a note to remove the option once that issue was fixed. The issue is closed.
- Proper fix: delete the option and the suit's setting, or give it an effect if a "skip the package" switch is still wanted (the `homebrew` value of `package` already installs nothing). Acceptance: no `skipPackage` attribute remains in the flake.
