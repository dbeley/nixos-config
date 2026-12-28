{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    # audacity
    # backrest
    beets
    # discord
    # feishin
    # heroic
    jellyfin-media-player
    losslesscut
    # musescore
    nautilus
    # python3Packages.subliminal
    quickemu
    shotcut
  ];

  programs.btop.package = pkgs.btop-rocm;
}
