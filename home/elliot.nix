{ pkgs, lib, hostname ? null, ... }:

{
  config = {

    home.username = "elliot";
    home.homeDirectory = "/home/elliot";
    home.stateVersion = "23.11";

    programs.home-manager.enable = true;

    programs.git = {
      enable = true;
      userName = "Elliot Marcusson";
      userEmail = "git@emarcusson.se";
    };

    # Firefox
    programs.firefox.enable = true;
    home.activation.restoreFirefoxProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      PROFILE_DIR="${HOME}/.mozilla/firefox/default"

      # Create if missing
      mkdir -p "$PROFILE_DIR"

      # Copy profile contents from tracked dotfiles
      cp -rT ${./../dotfiles/firefox/profile} "$PROFILE_DIR"

      echo "✔ Restored Firefox profile to $PROFILE_DIR"
    '';


    home.packages = with pkgs; [
      zoxide
      fzf
      zsh-powerlevel10k
      wofi
    ];
  };

  imports = [
    ./zsh.nix
    ./kitty.nix
    ./stylix.nix
    ./dolphin.nix
    ./hyprland.nix
  ];
}
