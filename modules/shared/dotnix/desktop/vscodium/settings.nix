{
  pkgs,
  pkgs-unstable,
  ...
}: {
  "extensions.ignoreRecommendations" = true;
  "extensions.experimental.affinity" = {
    "vscodevim.vim" = 1;
  };

  "workbench.colorTheme" = "Catppuccin Mocha";
  "workbench.iconTheme" = "catppuccin-perfect-mocha";
  "workbench.editor.highlightModifiedTabs" = true;
  "workbench.activityBar.location" = "top";
  "workbench.tree.renderIndentGuides" = "none";

  "editor.fontSize" = 18;
  "editor.rulers" = [80];
  "editor.tabSize" = 2;
  "editor.fontFamily" = "'MonoLisa', Menlo, Monaco, 'Courier New', monospace";
  "editor.fontLigatures" = "'calt' off, 'liga' on, 'ss01' on, 'ss07' on, 'ss09' on, 'ss11' on, 'ss16' on, 'ss18' on";
  "editor.minimap.enabled" = false;
  "editor.lineNumbers" = "relative";
  "editor.inlineSuggest.enabled" = true;
  "editor.inlayHints.enabled" = "off";
  "editor.formatOnSave" = false;
  "editor.guides.indentation" = false;

  "explorer.confirmDragAndDrop" = false;
  "explorer.autoReveal" = false;
  "explorer.confirmDelete" = false;

  "git.confirmSync" = false;
  "git.enableSmartCommit" = true;
  "git.openRepositoryInParentFolders" = "never";
  "merge-conflict.autoNavigateNextConflict.enabled" = true;

  "clang-format.executable" = "${pkgs-unstable.llvmPackages_20.clang-unwrapped}/bin/clang-format";

  "clangd.arguments" = [
    "--clang-tidy"
    "--background-index"
    "--background-index-priority=normal"
    "--ranking-model=decision_forest"
    "--completion-style=detailed"
    "--header-insertion=iwyu"
    "--limit-references=100"
    "--limit-results=100"
    "--include-cleaner-stdlib"
    "--all-scopes-completion"
    "-j=20"
  ];

  "rust-analyzer.inlayHints.parameterHints.enable" = false;
  "rust-analyzer.inlayHints.typeHints.enable" = false;
  "rust-analyzer.rustfmt.rangeFormatting.enable" = true;
  "rust-analyzer.check.command" = "clippy";
  "rust-analyzer.checkOnSave" = true;
  "rust-analyzer.lens.enable" = false;
  "rust-analyzer.restartServerOnConfigChange" = true;
  "rust-analyzer.server.path" = "rust-analyzer";
  "rust-analyzer.files.excludeDirs" = [
    ".direnv"
    ".devenv"
  ];

  "nix.serverPath" = "${pkgs.nil}/bin/nil";
  "nix.enableLanguageServer" = true;

  "github.copilot.enable" = {
    "*" = true;
    "plaintext" = true;
    "markdown" = false;
    "scminput" = false;
    "yaml" = false;
  };

  "direnv.restart.automatic" = true;

  "vim.hlSearch" = true;
  "vim.leader" = "<space>";
  "vim.handleKeys" = {
    "<C-l>" = false;
  };
  "vim.insertModeKeyBindings" = [
    {
      before = ["j" "j"];
      after = ["<Esc>"];
    }
  ];
  "vim.normalModeKeyBindings" = [
    {
      before = ["leader" "f" "s"];
      commands = ["workbench.action.files.save"];
    }
    {
      before = ["leader" "f" "t"];
      commands = ["workbench.files.action.focusFilesExplorer"];
    }
  ];
  "vim.visualModeKeyBindings" = [];
  "vim.operatorPendingModeKeyBindings" = [];
  "vim.insertModeKeyBindingsNonRecursive" = [];
  "vim.normalModeKeyBindingsNonRecursive" = [
    {
      before = ["K"];
      commands = ["editor.action.showDefinitionPreviewHover"];
      silent = true;
    }
  ];
  "vim.visualModeKeyBindingsNonRecursive" = [];
  "vim.operatorPendingModeKeyBindingsNonRecursive" = [];

  "[cpp]" = {
  };
  "[rust]" = {
    "editor.rulers" = [100];
    "editor.tabSize" = 4;
  };
}
