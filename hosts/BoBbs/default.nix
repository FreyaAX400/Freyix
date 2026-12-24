# BoBbs (the Bureau of BORG bullshit) is a small server designed to manage BORGN3T
# Primary function: RADIUS server + network services on RPi4
{
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../../modules/nixos
  ];

  networking.hostName = "BoBbs";
  time.timeZone = "America/Los_Angeles";

  # Use pre-built mainline kernel from cache.nixos.org (skips local RPi kernel compile)
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages;

  # Strip default initrd modules and keep only Pi 4 USB SSD boot essentials
  boot.initrd.includeDefaultModules = false;
  boot.initrd.availableKernelModules = [
    "xhci_pci" # VL805 USB 3.0 controller
    "usb_storage" # Standard USB mass storage
    "uas" # USB Attached SCSI (USB SSD enclosures)
    "pcie_brcmstb" # Pi 4 PCIe bridge
    "reset_raspberrypi" # Pi 4 reset controller
    "btrfs" # Root filesystem
    "vfat" # FAT32 boot partition (/boot/firmware)
  ];

  # Blacklist unused wireless, audio, and GPU drivers
  boot.blacklistedKernelModules = [
    "brcmfmac"
    "btbcm"
    "hci_uart"
    "vc4"
    "snd_bcm2835"
  ];
  # makes compiling for ARM not hard
  programs.nix-index.enable = lib.mkForce false;
  nixpkgs.overlays = [
    (
      final: prev:
      let
        stub = name: prev.runCommand "${name}-stub" { } "mkdir -p $out";
      in
      {
        # Fetch prebuilt ARM64 Neovim from GitHub and patch ELF linker paths
        neovim-unwrapped = prev.stdenv.mkDerivation rec {
          pname = "neovim-unwrapped";
          version = "0.13.0";

          src = prev.fetchurl {
            url = lib.concatStringsSep "/" [
              "https:/"
              "github.com"
              "neovim"
              "neovim"
              "releases"
              "download"
              "v${version}"
              "nvim-linux-arm64.tar.gz"
            ];
            hash = "sha256-K3AI9/fb95S12emiFCLWKbTkbfmJVLZ+yh4HAMIfmLg=";
          };

          nativeBuildInputs = [ prev.autoPatchelfHook ];
          buildInputs = [ prev.stdenv.cc.cc.lib ];

          installPhase = ''
            mkdir -p $out/share/applications
            cp -r bin lib share $out/
            touch $out/share/applications/nvim.desktop
          '';

          meta = prev.neovim-unwrapped.meta;
        };

        fastfetch = prev.microfetch;
        nix-output-monitor = stub "nom";
        nix-tree = stub "nix-tree";
        nix-index = stub "nix-index";
        nvd = stub "nvd";
        bcachefs-tools = stub "bcachefs-tools";
        nh = stub "nh";
      }
    )
  ];
  systemd.coredump.extraConfig = ''
    Storage=none
    ProcessSizeMax=0
  '';

  nixpkgs.buildPlatform = "x86_64-linux";
  nixpkgs.hostPlatform = "aarch64-linux";

}
