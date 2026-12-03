{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    openttd
    # simutrans # source build (simutrans + pak sets); too heavy for the i.MX8MP
    cataclysm-dda
  ];
}
