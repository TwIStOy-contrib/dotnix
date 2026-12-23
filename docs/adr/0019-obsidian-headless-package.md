# obsidian-headless package

The `ob` CLI (https://github.com/obsidianmd/obsidian-headless), the headless client for Obsidian Sync and Publish, is packaged from the published npm tarball. It requires Node.js 22 or newer (declared in its `engines` field), so the build uses `nodejs_22`.

The tarball ships no `package-lock.json` (only `cli.js`, `btime/`, `package.json` and `README.md`), but `buildNpmPackage` and `fetchNpmDeps` need a lock to resolve dependencies deterministically. A lock generated from the upstream `package.json` is vendored next to the package (`package-lock.json`) and copied in during `postPatch`.

`better-sqlite3` is a native Node addon (node-gyp, not N-API, so it is ABI-bound to the Node major it was built against). Its install script first tries to download a prebuilt binary; the Nix build sandbox has no network, so `npm_config_build_from_source=true` forces compilation. It bundles its own SQLite amalgamation, so only `python3` and the C++ toolchain from `stdenv.cc` are needed.

The upstream package ships a prebuilt `cli.js`, so there is no npm build step (`dontNpmBuild = true`), only the dependency install and the native rebuild.

The upstream license is UNLICENSED; the package is kept unfree so a packaged closure is never pushed to a public binary cache.
