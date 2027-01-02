# How GitHub users configure OpenCode with Nix

Date: 2027-01-02

## Scope

This survey compares eight primary sources: the upstream Home Manager `programs.opencode` module and seven real configuration repositories. It focuses on who owns each configuration file, whether OpenCode can rewrite it, how updates are deployed, and how secrets stay out of the Nix store and public Git history.

The examples are pinned to commits. They are an illustrative sample, not a popularity ranking. OpenCode V2 is the target for recommendations; V1 material is identified explicitly rather than presented as current practice.

## Version boundary: do not mix the three configuration files

| File | Role relevant to this survey | Nix implication |
| --- | --- | --- |
| `opencode.json` / `opencode.jsonc` | Server and agent configuration, including providers and the declarative default `model`. JSONC permits comments; the Home Manager module generates `opencode.json`. | Decide separately whether the default model is owned by Nix or by the application. A JSONC file is not made mutable merely by using JSONC. |
| `tui.json` | OpenCode 1 terminal settings. The upstream module retains `programs.opencode.tui` for this version. | Historical/V1 only for this report. Do not copy its `theme` or `keybinds` examples into a new V2 setup. |
| `cli.json` | OpenCode 2 terminal-client settings, with the V2 schema. The module explicitly says OpenCode 2 rewrites it when settings change in the TUI. | A read-only link conflicts with interactive client settings. Use a separate layer, a writable merge/seed strategy, or deliberately forbid interactive changes. |

The upstream option documentation states the V1/V2 split directly: `tui` writes `tui.json`, while V2 uses `cli.json` and `programs.opencode.cli` ([module, lines 248-307](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L248-L307)). Its warnings also say that V2 ignores the `tui` option and only migrates an existing `tui.json` when `cli.json` is absent ([module, lines 674-727](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L674-L727)).

There is also a filename precedence trap: the upstream module warns that an application-created `opencode.jsonc` can take precedence over its managed `opencode.json` without producing a file collision ([module, lines 191-197](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L191-L197)). Switching ownership models therefore requires checking both filenames.

## Main patterns

| Pattern | Representative sources | Can OpenCode own interactive changes? | Main trade-off |
| --- | --- | --- | --- |
| Read-only Nix-store-backed configuration | Home Manager defaults; `marmos91/dotfiles`; `petertriho/nix-config` for `opencode.json` | Not for a file that must be rewritten | Strong reproducibility; runtime writes can fail or collide with management |
| `mkOutOfStoreSymlink` to an owned checkout | `skanehira/dotfiles`; `whisperpine/nix-config` | The checkout is editable, but atomic replacement can silently detach the symlink | Immediate edits without a switch; weaker runtime ownership and machine-local path assumptions |
| Upstream `programs.opencode.mutableSettings` | `nix-community/home-manager` | Designed to leave the normal files writable while Nix supplies separate layers | Clean ownership split, but depends on a recent module and environment propagation |
| Activation copy or overwrite | `drgnxd/dotfiles` | Yes, between switches | Simple real files; a later switch can overwrite user edits |
| Activation merge | `davegallant/nix-config`; `petertriho/nix-config`; `drgnxd/dotfiles` | Yes for unowned keys; managed keys are restored on switch | Useful hybrid, but merge precedence, arrays, malformed JSON, and dry-run behavior become custom code |
| Seed once, then application-owned | `edmundmiller/dotfiles` | Yes, by explicit design | Preserves application state; repository changes no longer propagate after the first install |

Plain `text` or `source` under `home.file`/`xdg.configFile` should not be confused with an activation-created writable copy. Likewise, `mkOutOfStoreSymlink` changes the link destination, not the fact that the target is still a symlink.

## 1. Upstream Home Manager: immutable by default, layered mutability as an option

At the pinned upstream revision, `programs.opencode` provides separate `settings`, `tui`, and `cli` options. `settings` automatically adds the main config schema ([module, lines 222-246](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L222-L246)); `cli` adds the V2 CLI schema and documents TUI rewrites ([module, lines 276-307](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L276-L307)). The implementation generates store-backed files under `opencode/opencode.json`, `opencode/tui.json`, or `opencode/cli.json` as appropriate ([module, lines 729-786](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L729-L786)).

`mutableSettings` defaults to `false`. When enabled, it does **not** simply copy the generated JSON and mark it writable:

- declarative server settings go to `home-manager.json` and are selected with `OPENCODE_CONFIG`;
- V1 TUI settings go to `home-manager-tui.json` and use `OPENCODE_TUI_CONFIG`;
- V2 CLI settings go to `home-manager-cli.json`, while their actual JSON is supplied through `OPENCODE_CLI_CONFIG_CONTENT` because V2 has no alternate CLI path selector;
- the normal `opencode.json`/`opencode.jsonc` and `cli.json` names remain available for application-owned state.

These paths and environment variables are visible in [the implementation, lines 18-47](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L18-L47), and the ownership contract is documented in [the option, lines 163-199](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L163-L199). The V2 test confirms both that `home-manager-cli.json` is generated and that the normal `cli.json` is absent, with the same content exported through the session variable ([test, lines 18-49](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/tests/modules/programs/opencode/layer-cli.nix#L18-L49)).

This is the most direct built-in answer when Nix should supply a declarative layer while OpenCode retains writable user files. It is not equivalent to an activation merge, and writability does not give application writes precedence over declared values: upstream says declarative settings override global user settings, while project settings can still override the declarative layer. The option documentation also warns that session variables must reach launches outside the web service ([module, lines 181-189](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L181-L189)). A long-running server therefore needs the variables in its own process environment; exporting them only in an interactive shell is not sufficient.

**Version qualification:** the upstream survey links use Home Manager commit `ac63180fc2341417bb311f18ef021fe1ec2dcb9c`. Availability in other repositories' pinned inputs was not assumed. This repository's own input was checked separately as described below.

## 2. `mkOutOfStoreSymlink`: editable source, but not reliable application ownership

### `skanehira/dotfiles`: file-level links plus an explicit warning about V2 rewrites

This configuration links `opencode.json`, `cli.json`, a plugin, and `AGENTS.md` directly to an owned checkout ([`opencode.nix`, lines 23-45](https://github.com/skanehira/dotfiles/blob/62e2ff206808ce6bb638ce8cbd83a95b6bf8fb18/nix/modules/home/opencode.nix#L23-L45)). It deliberately links individual files rather than the whole configuration directory so runtime files do not flow back into the repository ([`opencode.nix`, lines 9-22](https://github.com/skanehira/dotfiles/blob/62e2ff206808ce6bb638ce8cbd83a95b6bf8fb18/nix/modules/home/opencode.nix#L9-L22)).

Most importantly, the author records an observed ownership failure: changing a theme in the V2 TUI writes a temporary file and renames it over `cli.json`, turning the symlink into a regular file and silently disconnecting it from the checkout. The stated policy is therefore to edit settings in the repository instead ([`opencode.nix`, lines 32-36](https://github.com/skanehira/dotfiles/blob/62e2ff206808ce6bb638ce8cbd83a95b6bf8fb18/nix/modules/home/opencode.nix#L32-L36)). This is stronger evidence than merely assuming that an out-of-store link is writable and therefore safe.

The same module keeps `service.json` outside Git because it contains an application-generated password. Activation updates only `hostname` with `jq`, preserving the password and other keys ([`opencode.nix`, lines 61-78](https://github.com/skanehira/dotfiles/blob/62e2ff206808ce6bb638ce8cbd83a95b6bf8fb18/nix/modules/home/opencode.nix#L61-L78)).

### `whisperpine/nix-config`: JSONC and V2 CLI as direct checkout links

This smaller example links `opencode.jsonc`, V2 `cli.json`, and several asset directories out of the store ([`default.nix`, lines 7-47](https://github.com/whisperpine/nix-config/blob/06b804733e98235696a63fc4240af1558b860587/home/opencode/default.nix#L7-L47)). The source files themselves confirm the split: server settings and comments are in [`opencode.jsonc`](https://github.com/whisperpine/nix-config/blob/06b804733e98235696a63fc4240af1558b860587/home/opencode/opencode.jsonc#L1-L59), while theme, keybinds, diffs, sessions, cursor, and tabs are in [`cli.json`](https://github.com/whisperpine/nix-config/blob/06b804733e98235696a63fc4240af1558b860587/home/opencode/cli.json#L1-L23).

This is a clear V2 layout, but the repository does not establish that interactive TUI edits remain linked. Given the concrete rename behavior documented by `skanehira`, this example should be read as an editable-source pattern, not proof of safe application self-modification.

## 3. Activation merges: keep a real writable file and define precedence

### `davegallant/nix-config`: declarative server config, selectively merged writable CLI

This repository uses `programs.opencode.settings` for the server configuration and pins its default `model` per host ([`opencode.nix`, lines 62-76](https://github.com/davegallant/nix-config/blob/123dd58e58c8213b95c33ddba7c22703648efb11/home/opencode.nix#L62-L76)). It separately creates a real `cli.json` during activation so `/themes` and other TUI settings remain writable ([`opencode.nix`, lines 26-60](https://github.com/davegallant/nix-config/blob/123dd58e58c8213b95c33ddba7c22703648efb11/home/opencode.nix#L26-L60)).

The merge is deliberately selective. Existing theme values are retained with `//=`; other chosen settings are enforced; an early return avoids rewriting an already conforming file. Thus the model remains declarative while client state can be application-owned. Secrets use environment references: `LITELLM_API_KEY` is named in the provider's `env` list and the gateway URL uses `{env:LITELLM_BASE_URL}`, rather than embedding either value in Nix ([`opencode.nix`, lines 176-189](https://github.com/davegallant/nix-config/blob/123dd58e58c8213b95c33ddba7c22703648efb11/home/opencode.nix#L176-L189)). The same file denies agent reads of several credential stores, including OpenCode's own `auth.json` ([`opencode.nix`, lines 119-140](https://github.com/davegallant/nix-config/blob/123dd58e58c8213b95c33ddba7c22703648efb11/home/opencode.nix#L119-L140)).

### `petertriho/nix-config`: read-only server file, custom mutable CLI layer

This module augments upstream `programs.opencode`: it leaves `opencode.json` read-only, disables the upstream generated `cli.json`, and invokes a custom `mkMutableJsonConfig` activation helper for V2 CLI settings ([`opencode.nix`, lines 52-93](https://github.com/petertriho/nix-config/blob/e2f8f4f8f6dcaf4ed3122024b47c0ea3e7379af3/modules/home-manager/programs/opencode.nix#L52-L93)). Its documented contract is “declared keys win, undeclared keys stay,” with declared arrays replacing existing arrays and malformed JSON failing the switch without changing the file.

The author chooses this over upstream `mutableSettings` because the latter passes CLI JSON through a session variable that new login sessions receive ([`opencode.nix`, lines 52-64](https://github.com/petertriho/nix-config/blob/e2f8f4f8f6dcaf4ed3122024b47c0ea3e7379af3/modules/home-manager/programs/opencode.nix#L52-L64)). That is a local design choice, not proof that the upstream approach fails in every launch environment; it does show why desktop, service, and already-running-shell launches must be tested.

The module also rejects a list of V1 keys in `settings` and rejects the V1 MCP shape ([`opencode.nix`, lines 14-38 and 65-79](https://github.com/petertriho/nix-config/blob/e2f8f4f8f6dcaf4ed3122024b47c0ea3e7379af3/modules/home-manager/programs/opencode.nix#L14-L79)). This is a useful example of enforcing the V1/V2 boundary in Nix rather than relying on schema compatibility with deprecated fields.

### `drgnxd/dotfiles`: writable generated files with two different merge directions

This larger activation module explicitly divides assets into read-only store links and OpenCode-writable real files ([`opencode.nix`, lines 1-12](https://github.com/drgnxd/dotfiles/blob/ee6d6395f33605bbcae464564637535621f43fea/home/modules/activation/opencode.nix#L1-L12)). It maintains a local server override, recursively merges it over the managed base, writes a real `opencode.json`, and marks it writable ([`opencode.nix`, lines 171-183 and 224-251](https://github.com/drgnxd/dotfiles/blob/ee6d6395f33605bbcae464564637535621f43fea/home/modules/activation/opencode.nix#L171-L251)). The checked-in base pins `model` and `small_model` ([`opencode.json`, lines 1-20](https://github.com/drgnxd/dotfiles/blob/ee6d6395f33605bbcae464564637535621f43fea/xdg/config/opencode/opencode.json#L1-L20)); local overrides have the final say when present.

For `cli.json`, precedence is intentionally reversed: current user content is the base and managed template values are the override. The helper preserves keys absent from the template, leaves symlinks alone, avoids replacing an unreadable file, and keeps the result writable ([`sync_opencode_cli_config.sh`, lines 1-52](https://github.com/drgnxd/dotfiles/blob/ee6d6395f33605bbcae464564637535621f43fea/home/modules/activation/sync_opencode_cli_config.sh#L1-L52)). Activation invokes that helper for the real V2 path ([`opencode.nix`, lines 216-222](https://github.com/drgnxd/dotfiles/blob/ee6d6395f33605bbcae464564637535621f43fea/home/modules/activation/opencode.nix#L216-L222)).

This is flexible, but it is a substantial custom state-management system. It should not be copied merely to avoid the built-in module without first deciding merge precedence and failure behavior.

## 4. Seed-once ownership and simple immutable configuration

### `edmundmiller/dotfiles`: bootstrap once, then let OpenCode own both files

Activation installs `opencode.jsonc` and `cli.json` with mode `0600` only when each target does not exist. The adjacent comment explicitly assigns subsequent ownership to OpenCode and the TUI settings dialog ([`default.nix`, lines 96-104](https://github.com/edmundmiller/dotfiles/blob/c551355dad63d52fefe4f69819579e7c4bb2991e/modules/agents/opencode/default.nix#L96-L104)). This is the clearest seed-once example: later edits to the repository template do not update an existing installation.

For a hosted GitHub MCP server, the same repository wraps the OpenCode binary and resolves `GITHUB_PAT` at launch rather than putting the token in generated JSON ([`default.nix`, lines 19-34](https://github.com/edmundmiller/dotfiles/blob/c551355dad63d52fefe4f69819579e7c4bb2991e/modules/agents/opencode/default.nix#L19-L34)).

### `marmos91/dotfiles`: immutable JSON with sops-backed file references

This configuration generates `opencode/opencode.json` with `builtins.toJSON` and pins the default model ([`opencode.nix`, lines 53-87](https://github.com/marmos91/dotfiles/blob/6140f52e7a1eb5c33bdb0ed6fe25234ba9780404/.config/nix-darwin/home/programs/utilities/opencode.nix#L53-L87)). Provider credentials are represented as `{file:...}` references to `config.sops.secrets.*.path`, so the Nix expression contains secret-file paths rather than the base URL and API key values ([`opencode.nix`, lines 53-64](https://github.com/marmos91/dotfiles/blob/6140f52e7a1eb5c33bdb0ed6fe25234ba9780404/.config/nix-darwin/home/programs/utilities/opencode.nix#L53-L64)).

The pinned file also places `theme` inside `opencode.json` ([`opencode.nix`, lines 83-87](https://github.com/marmos91/dotfiles/blob/6140f52e7a1eb5c33bdb0ed6fe25234ba9780404/.config/nix-darwin/home/programs/utilities/opencode.nix#L83-L87)). Treat that as a legacy/deprecated example, **not** as a V2 recommendation; V2 terminal settings belong in `cli.json` according to the upstream module cited above. The sops file-reference pattern is independently useful.

## 5. Secrets are a separate ownership problem

The selected repositories converge on references or runtime injection rather than secret values in generated JSON:

- sops secret paths through `{file:...}` in `marmos91/dotfiles`;
- environment-variable references in `davegallant/nix-config`;
- launch-time credential resolution in `edmundmiller/dotfiles`;
- preservation of an application-generated password in an unmanaged `service.json` in `skanehira/dotfiles`.

For the optional web service, upstream Home Manager exposes `web.environmentFile` and explicitly recommends it for `OPENCODE_SERVER_PASSWORD` to avoid exposing the secret in the Nix store ([module, lines 337-349](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix#L337-L349)). A secret interpolated into `settings`, `builtins.toJSON`, an activation script literal, or a checked-in JSON template does not gain this protection merely because the resulting file is writable.

These reference mechanisms keep secret values out of the Nix store and public Git history; they do not eliminate plaintext at runtime. A `{file:...}` consumer still reads a secret-bearing file, and an environment-injected value remains in the consuming process environment. The server process that actually loads the configuration must receive that environment, which is particularly important when OpenCode runs as a background service rather than as a child of the user's interactive shell.

## 6. What is and is not known about self-modification

The evidence supports these distinctions:

1. **V2 CLI settings:** upstream explicitly documents rewrites from the TUI, and `skanehira` documents an atomic-rename failure for an out-of-store symlink. Use a writable real file or the upstream content layer if themes and other client settings should be changeable interactively.
2. **Declarative model:** `davegallant`, `drgnxd`, and `marmos91` all pin `model` in the server configuration. In an activation-merge setup, whether an interactive edit survives depends on merge precedence and whether that key is managed.
3. **Application-owned server file:** upstream `mutableSettings` is designed to leave the normal server file writable, and `edmundmiller` deliberately seeds `opencode.jsonc` only once. These are suitable ownership models if application changes should persist.
4. **Interactive model-selection persistence:** the inspected Nix modules do not prove exactly when OpenCode V2 writes an interactively selected model, nor which filename it chooses in every configuration layout. This remains unconfirmed here. Do not infer it from the documented `cli.json` theme behavior; test the actual V2 build before promising persistence.

## Local fit for this repository

This repository locks Home Manager `release-26.11` at commit `475da2fb56cd614867ca5609822d0423463df245`. The exact locked module contains `programs.opencode.settings`, `programs.opencode.cli`, and `programs.opencode.mutableSettings`, including the V2 `OPENCODE_CLI_CONFIG_CONTENT` layer. No flake update is needed to use them.

The installed binary reports OpenCode `v2.7.0`. The current module writes `opencode.json` and legacy `tui.json` through explicit `xdg.configFile` entries, while the existing `cli.json` is already an application-owned regular file. Consequently, migrating to `programs.opencode` must remove those explicit entries rather than merely add `mutableSettings`; otherwise the old store-backed `opencode.json` remains under separate management. OpenCode V2 ignores `tui.json` once `cli.json` exists. Its supported V1 server fields can remain during the ownership migration and be converted to native V2 fields separately.

The current `{file:/run/agenix/...}` credential references remain compatible with this ownership model: they keep secret values out of generated JSON, but still rely on a plaintext secret file at runtime.

## Recommended model for this setup

1. Start from an explicit ownership decision for `opencode.json(c)` and `cli.json`; do not apply one symlink policy to the whole directory.
2. For a fully declarative setup, use upstream `programs.opencode.settings` plus `programs.opencode.cli`, keep `mutableSettings = false`, and accept that interactive changes are not authoritative. Keep V1 `tui` and `tui.json` out of new V2 configuration.
3. For a hybrid setup on a sufficiently recent Home Manager revision, evaluate `mutableSettings = true` first. It provides a built-in separation between Nix-owned layers and application-owned files. Verify environment propagation for terminal, desktop, web-service, and already-running-session launches.
4. If the standard `cli.json` path must contain the merged result, use a narrow activation merge modeled on `davegallant` or `petertriho`: preserve unowned keys, define managed-key precedence, handle invalid JSON, and test dry-run behavior. Do not silently reset the user's theme on every switch.
5. Use seed-once only when intentionally transferring ownership to OpenCode. It is not a mechanism for continuing to deploy template updates.
6. Reserve `mkOutOfStoreSymlink` for owned files that humans edit and OpenCode does not atomically replace. Prefer file-level links; do not rely on it for a TUI-rewritten `cli.json` without a test proving otherwise.
7. Keep secrets in sops/agenix files, environment references, launch-time credential helpers, or an application-owned state file. Never place the secret value itself in Nix-generated JSON or public templates.
8. Test the chosen model with the actual V2 binary: inspect the file type after activation, change a theme, change a model, run another switch, and confirm both precedence and persistence. Also check for a stray higher-precedence `opencode.jsonc`.

For this repository, the upstream layered option is available in the locked input and is the lowest-custom-code candidate. A small CLI-only activation merge is the next candidate when environment layering is unsuitable. The large synchronization machinery in `drgnxd/dotfiles` is evidence of what full ownership control costs, not a default template to import.

## Primary references

- [OpenCode V2 configuration](https://opencode.ai/docs/config/)
- [OpenCode V2 CLI settings](https://opencode.ai/docs/cli/config/)
- [OpenCode V1-to-V2 migration](https://opencode.ai/docs/migrate-v1/)
- [OpenCode MCP server configuration and CLI writes](https://opencode.ai/docs/mcp-servers/)
- [Home Manager `programs.opencode` module](https://github.com/nix-community/home-manager/blob/ac63180fc2341417bb311f18ef021fe1ec2dcb9c/modules/programs/opencode.nix)
- [skanehira/dotfiles: out-of-store links and service-state preservation](https://github.com/skanehira/dotfiles/blob/62e2ff206808ce6bb638ce8cbd83a95b6bf8fb18/nix/modules/home/opencode.nix)
- [whisperpine/nix-config: JSONC plus V2 CLI checkout links](https://github.com/whisperpine/nix-config/blob/06b804733e98235696a63fc4240af1558b860587/home/opencode/default.nix)
- [davegallant/nix-config: built-in settings and selective writable CLI merge](https://github.com/davegallant/nix-config/blob/123dd58e58c8213b95c33ddba7c22703648efb11/home/opencode.nix)
- [petertriho/nix-config: upstream-module augmentation and custom mutable CLI](https://github.com/petertriho/nix-config/blob/e2f8f4f8f6dcaf4ed3122024b47c0ea3e7379af3/modules/home-manager/programs/opencode.nix)
- [drgnxd/dotfiles: writable activation files and explicit merge precedence](https://github.com/drgnxd/dotfiles/blob/ee6d6395f33605bbcae464564637535621f43fea/home/modules/activation/opencode.nix)
- [edmundmiller/dotfiles: seed-once application ownership](https://github.com/edmundmiller/dotfiles/blob/c551355dad63d52fefe4f69819579e7c4bb2991e/modules/agents/opencode/default.nix)
- [marmos91/dotfiles: immutable generated JSON and sops references](https://github.com/marmos91/dotfiles/blob/6140f52e7a1eb5c33bdb0ed6fe25234ba9780404/.config/nix-darwin/home/programs/utilities/opencode.nix)

Repository layouts and module options can change. Recheck the pinned source and the actual Home Manager/OpenCode revisions before implementing an integration.
