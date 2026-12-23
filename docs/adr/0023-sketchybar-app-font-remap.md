# sketchybar-app-font remap

The font is built from the TwIStOy fork of kvndrsslr/sketchybar-app-font, which adds custom icon ligatures (for example `:pi:`) on top of upstream v2.0.62. The fork carries no release tags, so it is pinned to a commit. Its `pnpm-workspace.yaml` only declares lifecycle-script approvals and is removed from this single-package build; `fetchPnpmDeps` disables scripts.

Icons are remapped to Supplementary PUA-B (U+100000-U+10FFFD). That range is not used by the primary terminal font (Maple Mono NF CN) in any of its 16 style variants, and it can never collide with the BMP nerd-font icons (U+E000-U+F8FF), so a `symbol_map` or `font-codepoint-map` routing it to this font is never shadowed. kitty and ghostty both handle supplementary-plane PUA codepoints.

`remap_to_pua.py` rebuilds the fork's output with literal PUA characters:

- The icon-to-glyph mapping is read from GSUB ligature substitutions (lookup type 4). Upstream glyph names look like `:pi:` and `:safari:`; the icon is the name without the colons.
- Every Unicode cmap subtable has to be patched, the BMP-only format 4 ones and the full-Unicode format 12 ones alike. Patching only one lets the others shadow it, because fontTools' `getBestCmap()` and real text stacks prefer format 12. Only format 12 subtables are written, since format 4 and format 0 are 16-bit only and overflow above U+FFFF; format 12 stores BMP codepoints as well. The legacy Macintosh (platform 1) subtable is skipped, as it has no PUA glyphs anyway.
- Advance widths are rewritten to one cell (`glyph_width`, default 600). The source comes from svgtofont configured for sketchybar (the Cocoa text renderer), where every icon glyph has an advance of about 1411 units, roughly 2.35 times a monospace cell. Terminals size cells from the primary font's advance (Maple Mono NF CN uses 600 of unitsPerEm 1000), so an icon at 1411 spills across cells and renders off-center, clipped or invisible. The original LSB is kept so the glyph stays at its drawn x offset within the cell.
- The emitted `icon_map.sh` mirrors upstream `build.js`: mappings are grouped by icon to preserve the combined-case-branch shape, and the only change is the value, a literal PUA character, double-quoted so a wide character forms a single shell token. The Lua map strips the double quotes the upstream mappings carry for bash case patterns and keys entries with `[[...]]` long brackets, so multi-word and non-ASCII names need no extra escaping.

`preview-icons.sh` is a development tool that prints every glyph of a range (default U+100000 to U+10026F, the contiguous range the remapper assigns) for visual checks in kitty and ghostty. It uses only the standard library and is not part of the installed package.
