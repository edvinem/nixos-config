{ config, pkgs, ... }:

{
  home.file.".p10k.zsh".source = ../../dotfiles/zsh/.p10k.zsh;

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    sessionVariables = {
      PATH = "${config.home.profileDirectory}/bin:$PATH";
      SOPS_AGE_KEY_FILE = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    };

    profileExtra = ''
      # Autostart Hyprland only on tty1 and only if not already running
      if [[ -z $DISPLAY && $(tty) == /dev/tty1 && -x "$(command -v start-hyprland)" ]]; then
        exec start-hyprland
      fi
    '';

    initContent = ''
      # Zinit install if missing
      if [[ ! -f ~/.zinit/bin/zinit.zsh ]]; then
        mkdir -p ~/.zinit
        git clone https://github.com/zdharma-continuum/zinit ~/.zinit/bin
      fi
      source ~/.zinit/bin/zinit.zsh

      # Plugins
      zinit light zsh-users/zsh-autosuggestions
      zinit light zsh-users/zsh-syntax-highlighting
      zinit light jeffreytse/zsh-vi-mode
      zinit light zsh-users/zsh-completions

      # Theme
      zinit light romkatv/powerlevel10k
      [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

      # Shell tools
      # eval "$(zoxide init zsh)"

      # Keybindings
      bindkey -e
      bindkey '^p' history-search-backward
      bindkey '^n' history-search-forward

      # Aliases
      alias ls='ls -la --color'
      alias vim='nvim'
      alias c='clear'
      alias icat='kitten icat'
      alias nano='nano -c'
      alias home='cd ~'
      alias wifi='nmtui'
      alias rm='rm -rf'
      alias htop='htop -t -U'
      alias rsync='rsync -ravxHAXR'
      alias htop='htop -t -U'
      alias hm="nix run github:nix-community/home-manager --"
    '';
  };
}
