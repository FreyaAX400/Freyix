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

  freyix.desktop.enable = true;
  freyix.hardening.enable = true;
  freyix.gaming.enable = true;
  freyix.coding.enable = true;
  freyix.cad.enable = true;
  freyix.comms.enable = true;
  freyix.appimage.enable = true;
  freyix.nixpkgs-dev.enable = true;
  freyix.intrlnkd.enable = true;

  networking.hostName = "BladeRunner";
  time.timeZone = "America/Los_Angeles";

  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };

  environment.systemPackages = [ pkgs.sbctl ];

  sops.age.keyFile = "/var/lib/sops-nix/key.txt";
  sops.secrets.usbguard-rules = {
    sopsFile = ../../secrets/usbguard-rules.conf;
    format = "binary";
  };
  services.usbguard.ruleFile = config.sops.secrets.usbguard-rules.path;

}
