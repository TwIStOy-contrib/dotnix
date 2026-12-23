{
  config,
  lib,
  pkgs,
  dotnix-utils,
  ...
}: let
  cfg = config.dotnix.apps.socklink;

  socklinkPkg = pkgs.stdenvNoCC.mkDerivation {
    pname = "socklink";
    version = "0.3.4";
    src = pkgs.fetchFromGitHub {
      owner = "mshroyer";
      repo = "socklink";
      rev = "v0.3.4";
      hash = "sha256-O3WEiQ1wlbCIVcQkNPC4VbaAo75dn38ttnpWelEtp2A=";
    };

    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall
      install -Dm0755 socklink.sh $out/bin/socklink.sh
      # NixOS has no /bin/sh; rewrite the shebang to a store shell so the
      # script is directly executable (the tmux hooks invoke it by path).
      patchShebangs $out/bin/socklink.sh
      runHook postInstall
    '';

    meta = {
      description = "Zero-dependency SSH_AUTH_SOCK manager for tmux";
      homepage = "https://github.com/mshroyer/socklink";
      license = lib.licenses.mit;
      mainProgram = "socklink.sh";
      platforms = lib.platforms.unix;
    };
  };

  socklinkBin = "${socklinkPkg}/bin/socklink.sh";

  tmuxHooks = ''
    # --- socklink: point SSH_AUTH_SOCK at the active tmux client ---
    if-shell -b '"${socklinkBin}" test-tmux-feature client-active-hook' {
      set-hook -ga client-active 'run-shell "\"${socklinkBin}\" -c client-active set-server-link-by-name \"#{hook_client}\""'
    }
    set-hook -ga client-attached 'run-shell "\"${socklinkBin}\" -c client-attached set-server-link \"#{client_tty}\""'
    set-hook -ga session-created 'run-shell "\"${socklinkBin}\" -c session-created set-server-link \"#{client_tty}\""'
    set-hook -ga session-created 'run-shell "\"${socklinkBin}\" -c session-created set-tmux-env"'
  '';

  fishHook = ''
    # --- socklink: bind SSH_AUTH_SOCK to the active tmux client ---
    if status is-interactive
        if test -z "$TMUX"
            ${socklinkBin} set-tty-link -c shell-init
        else
            set -gx SSH_AUTH_SOCK (${socklinkBin} show-server-link)
        end
    end
  '';
in {
  options.dotnix.apps.socklink = {
    enable = lib.mkEnableOption ''
      socklink, a zero-dependency SSH_AUTH_SOCK manager for tmux.

      Installs the socklink.sh script and wires up the tmux server hooks
      (client-active / client-attached / session-created) plus the
      interactive shell hook that keeps SSH_AUTH_SOCK pointed at the
      currently active tmux client — even with multiple simultaneous
      clients using different hardware authenticators (e.g. YubiKeys).

      This is the declarative equivalent of running `socklink.sh setup`,
      so there is no need to edit .tmux.conf / .bashrc / .zshrc on the
      host. The tmux hooks are injected only when dotnix.apps.tmux is
      enabled, and the shell hook (fish) only when dotnix.apps.fish is
      enabled.
    '';

    package = lib.mkOption {
      type = lib.types.package;
      default = socklinkPkg;
      readOnly = true;
      description = "The socklink.sh package (read-only, for reference).";
    };
  };

  config = lib.mkIf cfg.enable {
    dotnix.hm.packages = [socklinkPkg];

    home-manager = lib.mkMerge [
      (lib.mkIf config.dotnix.apps.tmux.enable
        (dotnix-utils.hm.hmConfig {
          programs.tmux.extraConfig = tmuxHooks;
        }))
      (lib.mkIf config.dotnix.apps.fish.enable
        (dotnix-utils.hm.hmConfig {
          programs.fish.interactiveShellInit = fishHook;
        }))
    ];
  };
}
