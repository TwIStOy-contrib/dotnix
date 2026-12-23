# Zen Browser

Homebrew owns the macOS app, so `package` is `null` on darwin; Home Manager still manages its profiles.

Forced extensions are declared by extension id: 1Password is `{d634138d-c276-4fc8-924b-40a0ea21d284}`, Tampermonkey `firefox@tampermonkey.net`, Vimium `{d7742d87-e61d-4b78-b8a1-b469842139fa}` and Refined GitHub `{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}`.

In the spaces (`modules/shared/dotnix/desktop/zen/spaces/`), a route sets only its `reference`, because `matchType` defaults to `contains` and `openIn` and `id` are derived from the space. The `github:*` live-folder kinds in the personal space reuse the browser's logged-in github.com session; no token is configured.
