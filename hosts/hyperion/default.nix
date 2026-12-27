{
  config,
  lib,
  pkgs,
  ...
}:
{
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
  boot.extraModprobeConfig = ''
    options thinkpad_acpi fan_control=1
  '';
  boot.kernelPackages = pkgs.linuxPackages_latest;
  imports = [
    ../../modules/nixos
    ./hardware.nix
  ];
  freyix.enable.assembler = true;
  networking.hostName = "Hyperion";
  time.timeZone = "America/Los_Angeles";

  sops.age.keyFile = "/var/lib/sops-nix/key.txt";

}
