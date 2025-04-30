{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # elliot
    spotify
    vlc
    steam
    sops
    loupe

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

    # Nätverk/övervakning
    nmap
    mtr
    iperf3
    traceroute
    tcpdump
    whois
    dig
    
    # Audio/UI/Desktop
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
    git
    vscode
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
}
