{ pkgs, lib, ... }:
{
  home.sessionVariables = {
    # Prevent applications from creating unwanted directories
    XDG_DESKTOP_DIR = "$HOME";
    XDG_DOCUMENTS_DIR = "$HOME";
    XDG_DOWNLOAD_DIR = "$HOME";
    XDG_MUSIC_DIR = "$HOME";
    XDG_PICTURES_DIR = "$HOME";
    XDG_PUBLICSHARE_DIR = "$HOME";
    XDG_TEMPLATES_DIR = "$HOME";
    XDG_VIDEOS_DIR = "$HOME";
  };

  programs.btop = {
    enable = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };
}
