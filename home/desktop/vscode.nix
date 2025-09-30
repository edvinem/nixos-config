{ pkgs, lib, ... }:

{
  programs.vscode = {
    enable = true;
    package = pkgs.vscode;

    profiles.default = {
      userSettings = {
        "chat.editor.fontFamily" = "JetBrainsMono Nerd Font";
        "chat.editor.fontSize" = 16.0;
        "debug.console.fontFamily" = "JetBrainsMono Nerd Font";
        "debug.console.fontSize" = 16.0;
        "editor.fontFamily" = "JetBrainsMono Nerd Font";
        "editor.fontSize" = 16.0;
        "editor.inlayHints.fontFamily" = "JetBrainsMono Nerd Font";
        "editor.inlineSuggest.fontFamily" = "JetBrainsMono Nerd Font";
        "editor.minimap.enabled" = false;
        "editor.minimap.sectionHeaderFontSize" = 10.285714285714286;
        "explorer.confirmDelete" = false;
        "explorer.confirmDragAndDrop" = false;
        "markdown.preview.fontFamily" = "DejaVu Sans";
        "markdown.preview.fontSize" = 16.0;
        "scm.inputFontFamily" = "JetBrainsMono Nerd Font";
        "scm.inputFontSize" = 14.857142857142858;
        "screencastMode.fontSize" = 64.0;
        "terminal.integrated.fontSize" = 16.0;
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