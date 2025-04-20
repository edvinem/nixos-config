{ pkgs, ... }:
{
  programs.zsh.enable = true;
  programs.zsh.enableCompletion = true;
  programs.zsh.autosuggestion.enable = true;
  programs.zsh.syntaxHighlighting.enable = true;

  programs.zsh.oh-my-zsh = {
    enable = true;
    plugins = [ "git" "sudo" "aws" "kubectl" "kubectx" "command-not-found" ];
  };
}
