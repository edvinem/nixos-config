{ pkgs, lib, ... }:

{
  programs.vscode = {
    enable = true;
    package = pkgs.vscode;

    profiles.default = {
      userSettings = {
        "chat.editor.fontFamily" = lib.mkDefault "JetBrainsMono Nerd Font";
        "chat.editor.fontSize" = lib.mkDefault 16.0;
        "debug.console.fontFamily" = lib.mkDefault "JetBrainsMono Nerd Font";
        "debug.console.fontSize" = lib.mkDefault 16.0;
        "editor.fontFamily" = lib.mkDefault "JetBrainsMono Nerd Font";
        "editor.fontSize" = lib.mkDefault 16.0;
        "editor.inlayHints.fontFamily" = lib.mkDefault "JetBrainsMono Nerd Font";
        "editor.inlineSuggest.fontFamily" = lib.mkDefault "JetBrainsMono Nerd Font";
        "editor.minimap.enabled" = false;
        "editor.minimap.sectionHeaderFontSize" = lib.mkDefault 10.285714285714286;
        "explorer.confirmDelete" = false;
        "explorer.confirmDragAndDrop" = false;
        "markdown.preview.fontFamily" = lib.mkDefault "DejaVu Sans";
        "markdown.preview.fontSize" = lib.mkDefault 16.0;
        "scm.inputFontFamily" = lib.mkDefault "JetBrainsMono Nerd Font";
        "scm.inputFontSize" = lib.mkDefault 14.857142857142858;
        "screencastMode.fontSize" = lib.mkDefault 64.0;
        "terminal.integrated.fontSize" = lib.mkDefault 16.0;
        "workbench.colorTheme" = "Stylix";
        "json.schemas" = [
          {
            fileMatch = [ "/.docx.json" ];
            url = "https://raw.githubusercontent.com/Mehdi-Verfaillie/docx/main/src/config/.docx.schema.json";
          }
        ];
        "settingsSync.keybindingsPerPlatform" = true;
        "settingsSync.ignoredExtensions" = [];
        "settingsSync.ignoredSettings" = [];
        "settingsSync.ignoredGlobals" = [];
        "settingsSync.enable" = true;
      };
      extensions = with pkgs.vscode-extensions; [
        #ms-vscode.vscode-typescript-next
        #eamodio.gitlens
        #usernamehw.errorlens
      ];
    };
  };
}