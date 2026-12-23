# Squirrel with oh-my-rime

The stock oh-my-rime tree is deployed recursively under `~/Library/Rime`. The `*.custom.yaml` overrides are separate `home.file` entries merged on top of it (different `home.file` keys never collide), so the upstream files stay stock and updates just work.

Rime patch keys use slash-path syntax (`"style/candidate_list_layout"`). Nesting them as a map replaces the whole `style` block and wipes its sibling keys. `schema_list` is the exception: it is a list, which slash paths cannot address, so it is patched as a nested map and replaced wholesale with exactly the activated schemas. `menu/page_size` and `key_binder` are patched per schema, not in `default.custom.yaml`, because oh-my-rime duplicates those keys inside each `*.schema.yaml` for Rimetool compatibility and the schema-level patch wins. Reference: the oh-my-rime guide to configuration overrides, https://www.mintimate.cc/zh/guide/configurationOverride.html.

User dictionary learning is disabled (`translator/enable_user_dict: false`) to freeze candidate ordering: Rime stops recording selection frequency, so the order stays fixed by static dictionary weights instead of shifting with usage. The side effect is that no new words are auto-learned from user input. The candidate list is linear and `page_size` is 9.

Long-sentence accuracy comes from the Wanxiang language model (https://www.mintimate.cc/zh/guide/languageModel.html; upstream https://github.com/amzxyz/RIME-LMDG, the LTS release). `grammar/language` names the `.gram` file by its basename; the file is deployed to `~/Library/Rime/wanxiang-lts-zh-hans.gram`.

The upstream LTS release is mutable (`isImmutable: false`): its assets are re-uploaded periodically, which changes the content hash and breaks reproducible Nix fetches. The model is therefore fetched from an immutable release under TwIStOy-contrib/rime-assets. To move to a newer snapshot, create a new versioned release there (v3, v4, ...) and bump `url` and `hash` together; never overwrite an existing versioned release.
