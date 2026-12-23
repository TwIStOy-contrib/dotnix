# socklink keeps SSH_AUTH_SOCK on the active tmux client

socklink (https://github.com/mshroyer/socklink) is vendored as a fixed-output derivation pinned to a commit, because upstream is not a Nix flake. It is a single self-contained POSIX sh script (MIT, no runtime dependencies); `rev` and `hash` are bumped together to upgrade.

The absolute store path of `socklink.sh` is embedded into the tmux hooks and the shell init. The package also stays on PATH for manual use, for example `socklink.sh set-server-link` when debugging, per upstream's troubleshooting section.

`tmuxHooks` is the verbatim equivalent of what `socklink.sh setup` writes to `.tmux.conf` (`setup_tmux_conf()`), with the script path resolved to the Nix store. It is merged through `programs.tmux.extraConfig`, which is `types.lines`, so it composes with `dotnix.apps.tmux` without touching that module. `fishHook` translates the hooks that `setup_bashrc()` and `setup_zshrc()` emit: upstream's setup only targets bash and zsh, and its README asks for other shells to be handled manually. `status is-interactive` is the fish equivalent of bash's `[[ $- == *i* ]]` and zsh's `[[ -o interactive ]]`.

poi and taihou enable it so that `SSH_AUTH_SOCK` stays pointed at the active tmux client across simultaneous ssh and Eternal Terminal connections.
