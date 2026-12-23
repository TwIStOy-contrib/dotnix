# macOS defaults and device identifiers

`modules/darwin/system.nix` keeps the template's key repeat settings for vim-style navigation, where `hjkl` moves the cursor: press and hold is disabled (`ApplePressAndHoldEnabled = false`), `InitialKeyRepeat = 15` (the normal minimum, 225 ms; the maximum is 120, 1800 ms) and `KeyRepeat = 3` (the normal minimum is 2, 30 ms; the maximum is 120, 1800 ms).

Every hot corner is disabled: `1` is the disabled action. The corner labels next to the settings (Mission Control, Desktop, Application Windows, Lock Screen) name the corners, not the configured action.

Karabiner device conditions identify mice and keyboards by USB ids. The ids in `modules/darwin/dotnix/apps/karabiner.nix` belong to the Logi M650 L mouse (product 45098, 50504 and 45108, vendor 1133), the iqunix zone x75 keyboard (product 20754, vendor 12815) and the keydous nj80 pro keyboard (product 20517, vendor 12625).
