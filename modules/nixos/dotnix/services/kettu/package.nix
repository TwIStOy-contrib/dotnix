{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  glibc,
}: let
  version = "0.2.4";
  assets = {
    x86_64-linux = {
      name = "x64";
      hash = "sha256-WOZKx7Pl8vqXNZan0UF22ag/e77iXUO+tNPX55JWa90=";
    };
    aarch64-linux = {
      name = "arm64";
      hash = "sha256-Rbf0lCJXLVsUKCS81/e+wUuiMIyCAkBREoJskhZOOz4=";
    };
  };
  asset =
    assets.${stdenv.hostPlatform.system}
      or (throw "kettu: unsupported system ${stdenv.hostPlatform.system}");
in
  stdenv.mkDerivation {
    pname = "kettu";
    inherit version;

    src = fetchurl {
      url = "https://download.kettu.sh/download/v${version}/kettu-daemon-linux-${asset.name}.tar.gz";
      inherit (asset) hash;
    };

    nativeBuildInputs = [
      autoPatchelfHook
    ];

    buildInputs = [
      glibc
      stdenv.cc.cc
    ];

    dontBuild = true;
    dontStrip = true;

    installPhase = ''
      mkdir -p "$out/libexec" "$out/bin"
      cp -a . "$out/libexec/kettu"
      find "$out/libexec/kettu/daemon/node_modules/@node-datachannel" \
        -mindepth 1 -maxdepth 1 -type d -name '*-musl' -prune -exec rm -rf {} +
      ln -s ../libexec/kettu/bin/kettu "$out/bin/kettu"
    '';

    meta = {
      description = "Headless Kettu daemon for terminal coding agents";
      homepage = "https://github.com/KettuAI/Kettu";
      license = lib.licenses.agpl3Only;
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
      mainProgram = "kettu";
      platforms = builtins.attrNames assets;
    };
  }
