{ inputs, pkgs, config, lib, ... }:
{
  home.username = "nixuser";
  home.homeDirectory = lib.mkForce "/home/nixuser";
  home.stateVersion = "25.11";

  imports = [
    # Core
    ../../home/cli/core.nix
    ../../home/cli/zsh.nix
    ../../home/cli/git.nix
   ];
}