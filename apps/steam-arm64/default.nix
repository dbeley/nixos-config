{ inputs, ... }:
{
  imports = [ inputs.steam-arm64-nix.nixosModules.default ];

  nixpkgs.overlays = [ inputs.steam-arm64-nix.overlays.default ];

  programs.steam-arm64 = {
    enable = true;

    # nixpkgs' generic aarch64 kernel (4K pages, the Kconfig default) does
    # not state ARM64_4K_PAGES in the structured config the module reads, so
    # state the page size instead of letting the module derive it.
    pageSize = 4096;

    # FEX x86-64/i386 binfmt handler and the x86 rootfs mounted at
    # /run/fex-emu/rootfs: what Steam's FEX compatibility tool (x86 Linux
    # games and x86 Proton) needs on a 4K-page host.
    hostBinfmt = true;
  };

  # Wine/Proton use /dev/ntsync for Windows synchronization when it is there.
  boot.kernelModules = [ "ntsync" ];
}
