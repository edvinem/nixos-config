{ lib, options, ... }:

let
  identity = {
    name = "Elliot Marcusson";
    email = "git@emarcusson.se";
  };
  extra = {
    init.defaultBranch = "main";
    pull.rebase = true;
  };
in
{
  programs.git = {
    enable = true;
  }
  # Home Manager moved everything under `settings` (late 2025); support both.
  // (if options.programs.git ? settings then {
    settings = extra // { user = identity; };
  } else {
    userName = identity.name;
    userEmail = identity.email;
    extraConfig = extra;
  });
}
