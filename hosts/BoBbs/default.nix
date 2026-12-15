# BoBbs (the Bureau of BORG bullshit) is a small server designed to manage BORGN3T
# Primary function: RADIUS server + network services on RPi4
{
  config,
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

  # Enable your baseline modules (adjust as needed)

  # sops-nix secrets
  sops.age.keyFile = "/var/lib/sops-nix/key.txt";
  sops.secrets.usbguard-rules = {
    sopsFile = ../../secrets/usbguard-rules.conf;
    format = "binary";
  };
  services.usbguard.ruleFile = config.sops.secrets.usbguard-rules.path;
}
