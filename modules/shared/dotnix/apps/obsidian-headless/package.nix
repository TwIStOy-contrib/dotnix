{
  lib,
  buildNpmPackage,
  fetchurl,
  nodejs_22,
  python3,
}: let
  version = "0.0.14";
in
  buildNpmPackage {
    pname = "obsidian-headless";
    inherit version;

    src = fetchurl {
      url = "https://registry.npmjs.org/obsidian-headless/-/obsidian-headless-${version}.tgz";
      hash = "sha256-73UpjtOjVtyypN6Yxu/hCyrGSwBVYAcRi2rHBTXnMVY=";
    };

    nodejs = nodejs_22;

    postPatch = ''
      cp ${./package-lock.json} package-lock.json
    '';

    npmDepsHash = "sha256-ta0JnpEumLN92G0mGihsOrUNBfpbBlV3mEAFBCEcfKI=";

    nativeBuildInputs = [
      python3
    ];

    preConfigure = ''
      export npm_config_build_from_source=true
    '';

    dontNpmBuild = true;

    meta = with lib; {
      description = "Headless client for Obsidian Sync and Publish (the `ob` CLI)";
      homepage = "https://github.com/obsidianmd/obsidian-headless";
      license = licenses.unfree;
      mainProgram = "ob";
      platforms = platforms.darwin ++ platforms.linux;
    };
  }
