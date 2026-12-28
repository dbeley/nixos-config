{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Valve's client is an X11 program; niri runs it through xwayland-satellite,
  # which niri starts from PATH when it is installed.
  home.packages = lib.optionals (config.wayland.windowManager ? niri) [
    pkgs.xwayland-satellite
  ];
}
