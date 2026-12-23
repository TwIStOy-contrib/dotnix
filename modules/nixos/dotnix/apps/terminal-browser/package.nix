{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  buildFHSEnv,
}: let
  version = "0.15.2";
  channel = "stable";

  asset =
    if stdenv.hostPlatform.isAarch64
    then "arm64"
    else "x64";

  hashes = {
    x64 = "sha256-loGpTbes4QbM6GvxTcs/y6ekBOXmYOcL+c63Ks42sUY=";
    arm64 = "sha256-XbCZwMMDeTbysiz6n5qSk2fMJ1TZamMcLpG4hvZ9Dyo=";
  };

  bundle = stdenvNoCC.mkDerivation {
    pname = "terminal-browser-bundle";
    inherit version;

    src = fetchurl {
      url = "https://terminal-browser.sh/install/dl/${channel}/v${version}/terminal-browser-linux-${asset}.tar.gz";
      hash =
        hashes.${asset}
          or (throw "terminal-browser: no hash registered for ${asset}");
    };

    unpackPhase = ''
      mkdir -p $out
      tar -xzf $src -C $out --strip-components 1
    '';

    dontBuild = true;
    dontFixup = true;

    installPhase = ":";
  };
in
  buildFHSEnv {
    pname = "terminal-browser";
    inherit version;

    runScript = "${bundle}/bin/terminal-browser";

    dieWithParent = false;

    targetPkgs = pkgs:
      with pkgs; [
        alsa-lib
        at-spi2-atk
        at-spi2-core
        cairo
        cups
        dbus
        expat
        fontconfig
        freetype
        gdk-pixbuf
        glib
        gtk3
        harfbuzz
        icu
        libdrm
        libgbm
        libGL
        libnotify
        libpulseaudio
        libsecret
        libx11
        libxcb
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        libxshmfence
        nspr
        nss
        pango
        systemd
        vulkan-loader
        wayland
        xdg-utils
      ];

    meta = {
      description = "Chromium inside the terminal, with an agent-drivable CLI";
      homepage = "https://github.com/zenbu-labs/terminal-browser";
      license = lib.licenses.unfree;
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
      mainProgram = "terminal-browser";
      platforms = lib.platforms.linux;
    };
  }
