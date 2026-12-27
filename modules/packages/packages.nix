{ config, pkgs, lib, ... }:

{
  options.packages.packages.enable = lib.mkEnableOption "Enable common pentesting & haxing tools";

  config = lib.mkIf config.packages.packages.enable {
    environment.systemPackages = with pkgs; [
      gammastep # redshift removed from nixpkgs (unmaintained); gammastep is the fork
      mediainfo
      lshw
      ffmpeg
      upower
      parted
      gparted
      wget
      curl
      tree
      file
      htop
      fastfetch
      bottom 
      ripgrep
      fd
      lsof
      stow
      unzip
      zip
      gdu
      rsync
      grim
      swappy
      slurp
      nmap
      mtr
      iperf3
      traceroute
      tcpdump
      whois
      sops
      dig
      pavucontrol
      alsa-utils
      brightnessctl         # kontroll av ljusstyrka
      grim                  # screenshot tool för Wayland
      slurp                 # markera region för screenshot
      wl-clipboard          # clipboard för Wayland
      hyprpaper
      waybar
      kitty
      kdePackages.kio-extras #extra protocols support (sftp, fish and more)
      age
      ssh-to-age
      git
      helix                 # snabb terminalbaserad editor
      jq                    # JSON-CLI parser
      lazygit
      gcc
      gnumake
      cmake
      pkg-config
      hellwal
      flavours
      nsxiv
      pciutils
    ];
  };
}

  
 
