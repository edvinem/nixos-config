{ lib, config, pkgs, ... }:

# ── Desktop quality-of-life (system side) ─────────────────────────────────────
# Pairs with home/desktop/hypr-qol.nix (user side). Everything here is
# "should just work" plumbing: lock-screen PAM, fonts, mounts, nix tooling.

with lib;

let
  cfg = config.desktop.qol;
in
{
  options.desktop.qol = {
    enable = mkEnableOption "desktop quality-of-life defaults (fonts, hyprlock PAM, nh, zram, mounts)";

    flakePath = mkOption {
      type = types.str;
      default = "/home/elliot/nixos-config";
      description = "Where this repo is checked out. Used by `nh` so `nh os switch` needs no args.";
    };
  };

  config = mkIf cfg.enable {
    # Lock screen: registers the PAM service hyprlock needs to unlock at all.
    programs.hyprlock.enable = true;

    # File pickers / "Open with" dialogs for GTK + Hyprland apps
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

    # Fonts: nerd glyphs for bars, CJK for the waybar tooltips, colour emoji
    fonts = {
      enableDefaultPackages = true;
      packages = with pkgs; [
        inter
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        nerd-fonts.jetbrains-mono
        nerd-fonts.symbols-only
      ];
    };

    # Auto-mounting, trash, MTP phones, power info
    services.gvfs.enable = true;
    services.udisks2.enable = true;
    services.upower.enable = true;

    # Nix ergonomics: `nh os switch`, pretty diffs, automatic GC
    programs.nh = {
      enable = true;
      flake = cfg.flakePath;
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 7d --keep 5";
      };
    };
    nix.settings = {
      auto-optimise-store = true;
      trusted-users = [ "root" "@wheel" ];
    };

    # Run unpatched binaries (VS Code extensions, pip wheels, AppImages…)
    programs.nix-ld.enable = true;

    # Compressed RAM swap: keeps the desktop responsive when a big model is loaded
    zramSwap = {
      enable = true;
      memoryPercent = 25;
    };

    services.fstrim.enable = true;

    # 32-bit GL/Vulkan for Wine/Proton/Steam
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
  };
}
