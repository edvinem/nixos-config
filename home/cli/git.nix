{ pkgs, lib, ... }:
{
  programs.git = {
    enable = true;
    userName = "Elliot Marcusson";
    userEmail = "git@emarcusson.se";
    extraConfig = {
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };
}