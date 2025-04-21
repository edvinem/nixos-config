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

    # Restore Firefox profile (excluding userChrome.css and readonly extension data)
    home.activation.restoreFirefoxProfile = lib.mkAfter ''
      PROFILE_DIR="$HOME/.mozilla/firefox/default"

      mkdir -p "$PROFILE_DIR"

      # Copy profile (but skip any broken IndexedDB files)
      ${pkgs.rsync}/bin/rsync -av --delete \
        --exclude='chrome/' \
        --exclude='storage/default/moz-extension+++*/idb/*' \
        ${../dotfiles/firefox/profile}/ "$PROFILE_DIR"

      echo "✔ Restored Firefox profile to $PROFILE_DIR"
    '';

    # Symlink the userChrome.css from inside the flake
    home.file.".mozilla/firefox/default/chrome/userChrome.css" = lib.mkForce {
      source = ../dotfiles/firefox/profile/chrome/userChrome.css;
    };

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
