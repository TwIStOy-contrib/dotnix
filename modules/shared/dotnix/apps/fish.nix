{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  dotnix-utils,
  dotnix-constants,
  ...
}: let
  cfg = config.dotnix.apps.fish;
  isLinux = !pkgs.stdenv.hostPlatform.isDarwin;

  fishPkg = pkgs-unstable.fish;

  proxyHelpers = let
    proxyHost =
      builtins.head
      (builtins.match "^[a-zA-Z]+://([^:/]+)(:[0-9]+)?/?" cfg.proxyUrl);
    noProxyList = let
      base = ["localhost" "127.0.0.1" "::1"];
      isLocal = builtins.elem proxyHost base;
      extra = lib.optional (!isLocal) proxyHost;
    in
      lib.concatStringsSep "," (base ++ extra);
    proxyEnv = {
      http_proxy = cfg.proxyUrl;
      https_proxy = cfg.proxyUrl;
      all_proxy = cfg.proxyUrl;
      HTTP_PROXY = cfg.proxyUrl;
      HTTPS_PROXY = cfg.proxyUrl;
      ALL_PROXY = cfg.proxyUrl;
      no_proxy = noProxyList;
      NO_PROXY = noProxyList;
    };
    envArgs = vars:
      lib.concatStringsSep " "
      (lib.mapAttrsToList (n: v: "${n}=${lib.escapeShellArg v}") vars);
  in {
    option = {
      proxyUrl = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = "http://127.0.0.1:7893";
        description = ''
          HTTP/SOCKS proxy URL used by the `with-proxy` fish helper to route a
          single command (and by `proxy-on` to route the rest of the shell).
          Set to `null` to disable proxy helpers entirely on a host.

          Defaults to the local mihomo mixed-port (`dotnix.services.mihomo`).
        '';
      };
    };

    functions =
      {}
      // lib.optionalAttrs (cfg.proxyUrl != null) {
        with-proxy = ''
          if test (count $argv) -eq 0
              echo "usage: with-proxy COMMAND..." >&2
              return 1
          end
          env ${envArgs proxyEnv} $argv
        '';
        with-direct = ''
          if test (count $argv) -eq 0
              echo "usage: with-direct COMMAND..." >&2
              return 1
          end
          env http_proxy= https_proxy= all_proxy= \
              HTTP_PROXY= HTTPS_PROXY= ALL_PROXY= \
              no_proxy="*" NO_PROXY="*" \
              $argv
        '';
        proxy-on = ''
          set -gx http_proxy ${lib.escapeShellArg cfg.proxyUrl}
          set -gx https_proxy ${lib.escapeShellArg cfg.proxyUrl}
          set -gx all_proxy ${lib.escapeShellArg cfg.proxyUrl}
          set -gx HTTP_PROXY ${lib.escapeShellArg cfg.proxyUrl}
          set -gx HTTPS_PROXY ${lib.escapeShellArg cfg.proxyUrl}
          set -gx ALL_PROXY ${lib.escapeShellArg cfg.proxyUrl}
          set -gx no_proxy ${lib.escapeShellArg noProxyList}
          set -gx NO_PROXY ${lib.escapeShellArg noProxyList}
          echo "proxy on: ${cfg.proxyUrl}"
        '';
        proxy-off = ''
          set -e http_proxy; set -e https_proxy; set -e all_proxy
          set -e HTTP_PROXY; set -e HTTPS_PROXY; set -e ALL_PROXY
          set -e no_proxy; set -e NO_PROXY
          echo "proxy off"
        '';
        proxy-status = ''
          if set -q http_proxy
              echo "proxy on: $http_proxy"
          else
              echo "proxy off"
          end
        '';
      };
  };
in {
  options.dotnix.apps.fish =
    {
      enable = lib.mkEnableOption "Enable module dotnix.apps.fish";
    }
    // (lib.optionalAttrs isLinux
      (proxyHelpers.option
        // {
          loginShell = lib.mkEnableOption "fish as the account's login shell (NixOS only)";
        }));

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      home-manager = dotnix-utils.hm.hmConfig {
        programs.fish = {
          enable = true;
          package = fishPkg;
          generateCompletions = false;
          interactiveShellInit = lib.mkMerge [
            (lib.mkOrder 700 ''
              # TERM_THEME follows fish 4.x's native $fish_terminal_color_theme.
              # That variable is read-only and only populated at the FIRST prompt
              # (not during interactiveShellInit), so it can't be read inline —
              # react via an --on-variable handler (the same mechanism fish uses
              # for its own syntax highlighting). It fires at first prompt and on
              # every later change (live OS appearance switches). Default dark.
              set -gx TERM_THEME dark
              function _dotnix_sync_term_theme --on-variable fish_terminal_color_theme
                  if test "$fish_terminal_color_theme" = light
                      set -gx TERM_THEME light
                  else if test "$fish_terminal_color_theme" = dark
                      set -gx TERM_THEME dark
                  else if set -q TMUX
                      if test (tmux display-message -p "#{client_theme}" 2>/dev/null) = light
                          set -gx TERM_THEME light
                      else
                          set -gx TERM_THEME dark
                      end
                  else
                      set -gx TERM_THEME dark
                  end
              end
            '')
            ''
              set fish_greeting

              export GITHUB_TOKEN="$(cat ${config.age.secrets.github-cli-access-token.path})"
            ''
          ];
          plugins = [
            {
              name = "foreign-env";
              src = pkgs.fetchFromGitHub {
                owner = "oh-my-fish";
                repo = "plugin-foreign-env";
                rev = "b693237c3027b81ac3760d60d159d2be4925ed1c";
                sha256 = "sha256-JyAFxYkPQZs4TfVfBVPKa202SXsAZCyCLzVW+6/PASA=";
              };
            }
          ];
          shellAliases = {
            ll = "eza -l --icons -a --group-directories-first --git";
            glr = "git pull --rebase";
            gco = "git checkout";
            gst = "git status";
            gd = "git diff";
            glg = "git log --graph";
            gaa = "git add --all";
            gcm = "git commit -m";
            gp = "git push";
            nvi = "nvim";
            v = "nvim";
            j = "just";
            lg = "lazygit";
            tdev = "tmux atta -t dev || tmux new -s dev";
            goto = "kitten ssh --kitten forward_remote_control=yes";
            ts = "tailscale";
          };
          functions =
            {}
            // lib.optionalAttrs isLinux proxyHelpers.functions;
        };
      };
    }
  ]);
}
