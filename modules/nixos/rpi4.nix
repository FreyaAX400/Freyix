# DUMB BITCH MODULE FOR DUMB BITCH HARDWARE (module for ARM trash devices specifically the garbage called an RPi4)
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.rpi4;
in
{
  options.freyix.rpi4.enable = lib.mkEnableOption "Raspberry Pi 4 hardware and bootloader support";

  config = lib.mkIf cfg.enable {
    hardware.raspberry-pi.firmware = {
      enable = true;
      uboot.enable = true;
    };

    boot.initrd.availableKernelModules = [
      "usb_storage"
      "btrfs"
    ];

    boot.supportedFilesystems = lib.mkForce [
      "btrfs"
      "ext4"
      "vfat"
    ];
  };
}
