{nixpkgs, ...}: let
  isVimTemplateFile = path:
    nixpkgs.lib.strings.hasPrefix ".vim-template:" path;
  isDefaultNix = path: path == "default.nix";
  isNixFile = path:
    !(isDefaultNix path)
    && !(isVimTemplateFile path)
    && nixpkgs.lib.strings.hasSuffix ".nix" path;
  directoryContainsDefaultNix = path:
    builtins.pathExists
    (path + "/default.nix");
  mkIfNixModule = root: path: filetype: let
    fullPath = root + "/" + path;
  in
    (filetype == "directory" && directoryContainsDefaultNix fullPath)
    || (filetype == "regular" && isNixFile path);
in {
  listModules = path: let
    isNixModule = mkIfNixModule "${path}";
    allFiles = builtins.readDir path;
  in
    builtins.map
    (f: (path + "/${f}"))
    (
      builtins.attrNames
      (nixpkgs.lib.attrsets.filterAttrs isNixModule allFiles)
    );

  pathFromRoot = nixpkgs.lib.path.append ../../.;
}
