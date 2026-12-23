{
  lib,
  osConfig,
  ...
}: {
  programs.fish.loginShellInit = let
    dquote = str: "\"" + str + "\"";

    makeBinPathList = map (path: path + "/bin");
  in ''
    fish_add_path --move --prepend --path ${lib.concatMapStringsSep " " dquote (makeBinPathList osConfig.environment.profiles)}
    set fish_user_paths $fish_user_paths
  '';
}
