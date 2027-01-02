{ pkgs, ... }:
{
  home.packages = with pkgs; [
    brightnessctl
    ffmpeg
    ffmpegthumbnailer
    gh
    # htop
    imagemagick
    just
    keepassxc
    libreoffice-stable
    nitch
    nix-tree
    p7zip
    pwvucontrol
    wireguard-tools
    yt-dlp
  ];

  services.mpris-proxy.enable = true;
}
