{ config, pkgs, lib, ... }:

let
  dolphin-wrapped = pkgs.writeShellScriptBin "dolphin" ''
    export QT_QPA_PLATFORMTHEME=qt6ct
    export QT_STYLE_OVERRIDE=kvantum
    export KVANTUM_THEME=Fluent-Dark
    export QT_PLUGIN_PATH="${pkgs.qt6Packages.qtstyleplugin-kvantum}/lib/qt-6/plugins"
    exec ${pkgs.kdePackages.dolphin}/bin/dolphin "$@"
  '';
in {
  home.packages = with pkgs; [
    qt6ct
    qt6Packages.qtstyleplugin-kvantum
    papirus-icon-theme
    dolphin-wrapped
  ];

  # Theme files
  home.file.".config/kdeglobals".source =
    ../dotfiles/dolphin/kdeglobals;

  home.file.".config/Kvantum/Fluent-Dark/Fluent-Dark.kvconfig".source =
    ../dotfiles/dolphin/kvantum/Fluent-Dark/Fluent-Dark.kvconfig;

  home.file.".config/Kvantum/Fluent-Dark/Fluent-Dark.kvstyle".source =
    ../dotfiles/dolphin/kvantum/Fluent-Dark/Fluent-Dark.kvstyle;

  home.file.".config/Kvantum/Fluent-Dark/Fluent-Dark.svg".source =
    ../dotfiles/dolphin/kvantum/Fluent-Dark/Fluent-Dark.svg;

  # Ensure correct Qt env vars
  home.sessionVariables = {
    QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";
    QT_STYLE_OVERRIDE = "kvantum";
    KVANTUM_THEME = "Fluent-Dark";
    QT_PLUGIN_PATH = "${pkgs.qt6Packages.qtstyleplugin-kvantum}/lib/qt-6/plugins";
  };

  # Ensure wrapper is prioritized
  programs.zsh.sessionVariables = {
    PATH = "${config.home.profileDirectory}/bin:$PATH";
  };
}
