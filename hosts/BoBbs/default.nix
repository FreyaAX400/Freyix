# BoBbs (the Bereau of BORG bullshit) is a small server designed to manage BORGN3T its primary function is running a RADIUS server to authenticate devices as well as other network services in the future it may also manage networking gear although thismay be allocated to another device
# the target platform is an RPi4
{
  config,
  lib,
  pkgs,
  ...
}:
{
  boot.kernelPackages = pkgs.linuxPackages_latest;
  imports = [
    ../../modules/nixos
    ./hardware.nix
  ];

  networking.hostName = "BoBbs";
  time.timeZone = "America/Los_Angeles";

  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.canTouchEfiVariables = true;

  environment.systemPackages = [ pkgs.sbctl ];

  sops.age.keyFile = "/var/lib/sops-nix/key.txt";
  sops.secrets.usbguard-rules = {
    sopsFile = ../../secrets/usbguard-rules.conf;
    format = "binary";
  };
  services.usbguard.ruleFile = config.sops.secrets.usbguard-rules.path;

}
