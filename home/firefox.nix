{ config, pkgs, ... }:

{
    # Firefox
    programs.firefox.enable = true;

    home.activation.applyFirefoxScript = lib.mkAfter ''
        echo "▶ Running apply_firefox.py..."
        ${pkgs.python3}/bin/python3 /home/elliot/nixos-config/scripts/apply_firefox.py
    '';

    # Restore Firefox profile (excluding chrome/ and broken IDB)
    #home.activation.restoreFirefoxProfile = lib.mkAfter ''
    #  PROFILE_DIR="$HOME/.mozilla/firefox/default"
    #
    #  mkdir -p "$PROFILE_DIR"
    #
    #  ${pkgs.rsync}/bin/rsync -av --delete \
    #    --exclude='chrome/' \
    #    --exclude='storage/default/moz-extension+++*/idb/*' \
    #    ${../dotfiles/firefox/profile}/ "$PROFILE_DIR"
    #
    #  echo "✔ Restored Firefox profile to $PROFILE_DIR"
    #'';

    # Symlink userChrome.css into correct profile dir
    #home.file.".mozilla/firefox/default/chrome/userChrome.css" = lib.mkForce {
    #  source = ../dotfiles/firefox/profile/chrome/userChrome.css;
    #};
}
