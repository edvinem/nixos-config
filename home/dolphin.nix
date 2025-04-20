{ config, pkgs, lib, ... }:

{
    # Dolphin dots
    home.file.".config/kdeglobals".source = ../dotfiles/dolphin/kdeglobals;
    home.file.".config/Kvantum/Fluent-Dark/Fluent-Dark.kvconfig".source = ../dotfiles/dolphin/kvantum/Fluent-Dark/Fluent-Dark.kvconfig;
    home.file.".config/Kvantum/Fluent-Dark/Fluent-Dark.kvstyle".source = ../dotfiles/dolphin/kvantum/Fluent-Dark/Fluent-Dark.kvstyle;

    # Set environment for qt theming
    home.sessionVariables = {
      QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";
      QT_STYLE_OVERRIDE = "kvantum";
      KVANTUM_THEME = "KvRedBlur";
    };
}
