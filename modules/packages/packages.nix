{ config, pkgs, lib, ... }:

{
  options.packages.packages.enable = lib.mkEnableOption "Enable common pentesting & haxing tools";

  config = lib.mkIf config.packages.packages.enable {
    environment.systemPackages = with pkgs; [
      redshift
      mediainfo
      ffmpeg
      upower

      # Terminalverktyg
      wget
      curl
      tree
      file
      htop
      neofetch
      bottom                # modern htop-alternativ
      ripgrep               # snabb sökning (som grep/ag)
      fd                    # modern 'find'
      lsof
      stow
      unzip
      zip
      gdu
      rsync

      # screenshot
      grim
      swappy
      slurp

      # Nätverk/övervakning
      nmap
      mtr
      iperf3
      traceroute
      tcpdump
      whois
      sops
      dig
      
      # Audio/UI/De  sktop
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

      # Dev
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
      
      # Python 3
      (python3.withPackages (ps: with ps; [
        pyyaml
        requests
        matplotlib
        numpy
        scikit-learn
        numpy
        pillow
      ]))
    ];
  };
}

  
 