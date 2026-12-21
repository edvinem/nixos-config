{ pkgs, lib, ... }:

{
  home.packages = with pkgs; [
    # steam

    # Launchers
    # lutris           # Fucking Depends on Steam
    heroic           # Epic Games and GOG launcher
    bottles          # Windows software manager

    mangohud         # Performance overlay
    goverlay         # MangoHud configurator
    gamemode         # Optimize system for gaming
    gamescope        # SteamOS session compositing window manager
    antimicrox       # Map keyboard/mouse to gamepad
    # obs-studio     # Via option?

    # Emulators
    # retroarch
    # pcsx2          # PS2
    # rpcs3          # PS3
    # dolphin-emu    # GameCube/Wii
    
    (pkgs.wineWow64Packages or pkgs.wineWowPackages).stable
    winetricks
    # nvtop
  ];

  home.sessionVariables = {
    # Enable MangoHud by default (can be toggled per-game)
    # MANGOHUD = "1";
    
    # Enable GameMode for all games
    # LD_PRELOAD = "${pkgs.gamemode}/lib/libgamemode.so";
  };

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      # obs-pipewire-audio-capture
      # obs-vkcapture
      # obs-gstreamer
    ];
  };

  # MangoHud configuration
  home.file.".config/MangoHud/MangoHud.conf".text = ''

    toggle_hud=Shift_R+F12
    
    # What to display
    fps
    frametime
    frame_timing
    gpu_stats
    gpu_temp
    gpu_power
    cpu_stats
    cpu_temp
    cpu_power
    ram
    vram
    
    # Position and style
    position=top-left
    background_alpha=0.5
    font_size=24
    
    # Logging (Shift_L+F2 to start/stop)
    output_folder=/tmp
    log_duration=30
    toggle_logging=Shift_L+F2
  '';
}
