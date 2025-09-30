{ pkgs, lib, ... }:
{
  programs.btop = {
    enable = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };
}