{ config, pkgs, lib, ... }:

{
    # Dolphin dots
    home.file.".config/kdeglobals".source = ../dotfiles/dolphin/kdeglobals;
    home.file.".config/Kvantum/KvRedBlur/KvRedBlur.kvconfig".source = ../dotfiles/dolphin/kvantum/KvRedBlur/KvRedBlur.kvconfig;
    home.file.".config/Kvantum/KvRedBlur/KvanKvRedBlurtum.kvstyle".source = ../dotfiles/dolphin/kvantum/KvRedBlur/KvRedBlur.kvstyle;

    # Set environment for qt theming
    home.sessionVariables = {
      QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";
      QT_STYLE_OVERRIDE = "kvantum";
      KVANTUM_THEME = "KvRedBlur";
    };
}
