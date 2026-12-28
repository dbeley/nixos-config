{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.packages = lib.optional config.programs.ghostty.enable pkgs.ghostty.terminfo;

  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      shell-integration-features = "ssh-terminfo,ssh-env";
      gtk-single-instance = false;
      window-decoration = false;
      window-padding-y = 10;
      window-padding-x = 10;
      window-inherit-working-directory = false;
    };
  };
}
