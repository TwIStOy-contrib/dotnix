# yabai

The scripting addition is loaded at the very top of `yabairc` (`sudo yabai --load-sa`), with a `dock_did_restart` signal that reloads it, as the yabai wiki requires. The rest of the file is plain `yabai -m config` and `yabai -m rule` calls, read through `services.yabai.extraConfig`.

Windows are assigned to spaces by app: space 1 (`development:term`) gets kitty, and space 3 (`development:ide/gui`) gets Neovide. System Settings, Reminders, About This Mac, Surge, Telegram, Copilot for Xcode and `.*it-bin.*` are left unmanaged, and Digital Colour Meter is sticky on all spaces.
