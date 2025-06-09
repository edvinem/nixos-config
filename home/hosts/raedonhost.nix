{ config, pkgs, lib, hostname, ... }:

{
    home.file = {
      #".config/Code/User/settings.json".source = ../../dotfiles/Code/User/settings.json;
      #".config/rofi/custom.rasi".source = ../../dotfiles/rofi/custom.rasi;
      #".config/waybar/style.css.template".source = ../../dotfiles/waybar/style.css.template;
      #".config/vesktop/Base16.theme.css".source = ../../dotfiles/vesktop/Base16.theme.css;
      #".config/kitty/base16.conf".source = ../../dotfiles/kitty/base16.conf;
      #".mozilla/firefox/kww4ax8k.default/chrome/userChrome.css".source = ../../dotfiles/firefox/kww4ax8k.default/chrome/userChrome.css;

    };

}
