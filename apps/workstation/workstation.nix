{ pkgs, ... }:
{
  home.packages = with pkgs; [
    brightnessctl
    ffmpeg
    ffmpegthumbnailer
    gh
    # gnome-system-monitor
    # htop
    imagemagick
    just
    keepassxc
    # libreoffice-stable # source build on aarch64 (no binary cache)
    nitch
    nix-tree
    p7zip
    pwvucontrol
    wireguard-tools
    yt-dlp
  ];

  # dconf = {
  #   enable = true;
  #   settings = {
  #     "org/gnome/gnome-system-monitor" = {
  #       graph-update-interval = 2000;
  #       graph-data-points = 600;
  #       update-interval = 5000;
  #       disks-interval = 10000;
  #     };
  #   };
  # };

  services.mpris-proxy.enable = true;
}
