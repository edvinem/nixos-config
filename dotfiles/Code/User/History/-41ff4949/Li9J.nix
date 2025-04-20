{ pkgs, lib, hostname ? null, ... }:

{
  config = {
    home.username = "elliot";
    home.homeDirectory = "/home/elliot";
    home.stateVersion = "23.11";

    imports = [
      ./zsh.nix
      ./kitty.nix
      ./hyprland.nix
    ];

    stylix.targets.firefox.profileNames = [ "default" ];

    programs.home-manager.enable = true;

    programs.git = {
      enable = true;
      userName = "Elliot Marcusson";
      userEmail = "git@emarcusson.se";
    };

    programs.firefox.enable = true;

    home.packages = with pkgs; [
      zoxide
      fzf
      zsh-powerlevel10k
    ] ++ lib.optionals (hostname == "nvidiahost") [
      pkgs.nvidia-settings
    ];
  };
}
