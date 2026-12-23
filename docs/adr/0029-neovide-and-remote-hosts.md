# Neovide and remote hosts

On darwin, neovide runs from the homebrew cask binary (`/Applications/Neovide.app/Contents/MacOS/neovide`) rather than from a nix package (neovide/neovide#915); `dotnix.desktop.neovide.package` selects stable, unstable or homebrew for the other hosts.

Remote hosts are reached through a persistent `nvim --listen` plus an Eternal Terminal tunnel, instead of pretending ssh is a neovim binary. et reconnects the tunnel on its own, so a dropped link neither kills the remote server nor forces neovide to spawn a new nvim. The details of the wrappers are documented next to the code in the wrapper strings of `modules/shared/dotnix/desktop/neovide.nix`.

`neovide-relay.py` sits between neovide and the et forward:

- It copies each direction until either socket dies, then closes both. `:detach` does not produce a local EOF through an et forward (nvim sends `error_exit` and half-closes, and the forward keeps the read side up), and Neovide only reconnects after this socket actually closes.
- Each read is forwarded unchanged. Neovide's reader already assembles a short read into a full msgpack value; rewriting the cuts would make it treat one read as a finished message and either panic or paint a broken grid. Restart scanning keeps its own buffer.
- It scans the raw bytes for the packed `restart` and `error_exit` events. `restart` is `["restart", [<listen-addr>]]`, packed as the fixstr `restart` immediately followed by a one-element array whose element is the address; scanning for the plain words would match ordinary grid text and make Neovide drop the session. `:detach` sends `["error_exit", [0]]` and then closes the UI channel; the close does not survive an et forward, so the relay drops the session itself once that event has been forwarded.
