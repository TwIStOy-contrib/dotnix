# Kettu package and daemon

Kettu's daemon release is a self-contained bundle with its own Node.js runtime, native addons, helpers, web client and launcher. The package keeps that layout intact under `libexec/kettu` because the addons are built for the bundled runtime. `autoPatchelfHook` rewrites the ELF interpreters and RPATHs to the pinned Nix glibc and GCC runtime; the musl node-datachannel variants are removed because NixOS here uses glibc. Upgrading means changing the version and hashes in `package.nix`, not running the official installer or `kettu update`.

The updater only supports upstream's installer-managed `versions/<version>/daemon` layout. Running from `libexec/kettu/daemon` deliberately makes both local and remote self-updates unavailable while leaving normal daemon operation intact.

`dotnix.services.kettu` declares a system service rather than upstream's systemd user service. It runs as the regular dotnix user so agents can read that user's configuration and projects, with HOME and the working directory kept in that user's home. Kettu's own identity, sessions and logs are separated into `/var/lib/kettu` through `KETTU_DAEMON_DATA` and `StateDirectory`. The service PATH includes the per-user Home Manager profile and the system profile so installed agent CLIs remain available.

The same data variable is set for interactive sessions, making the packaged CLI control the system daemon. Use `systemctl` for service lifecycle operations; `kettu service install`, `kettu restart` and `kettu update` belong to upstream's user-service and self-updating installation model.
