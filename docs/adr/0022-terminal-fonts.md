# Terminal fonts

Symbol fonts are routed into the terminals by codepoint range. The RunCat font is installed on every host so its maps always resolve; sketchybar-app-font is enabled by the desktop suit only, where sketchybar consumes it.

- The RunCat icon font (family `icomoon`, `modules/shared/dotnix/fonts/runcat`) covers U+E900-U+E904. kitty's `symbol_map` and ghostty's `font-codepoint-map` route that range to it so the pi-runcat loading indicator animates in the terminal.
- sketchybar-app-font, built from the TwIStOy fork of kvndrsslr/sketchybar-app-font, is consumed by sketchybar on graphical hosts. Terminals cannot use the upstream ligature form, so its icons are remapped to Private Use Area codepoints (ADR 0023) and that range is mapped in the terminals too, which makes the app icons render there.
- Nerd Font symbols are mapped in kitty to the configured Nerd Font family, group by group (`map-nerd-icon-ranges` in `modules/shared/dotnix/desktop/kitty/font-utils.nix`, behind `dotnix.desktop.terminal.map-nerdfont-ranges`): Seti-UI + Custom, Heavy Angle Brackets, Box Drawing, Devicons, Powerline Symbols, Powerline Extra Symbols, Pomicons, Font Awesome, Font Awesome Extension, Material Design Icons, Power symbols, Weather, Octicons and Font Logos.

The kitty remote-control watcher `adjust-font-size-on-resize.py` picks a font size on resize that shows about 200 columns of text.
