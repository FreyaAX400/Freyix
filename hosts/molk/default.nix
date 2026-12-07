# MoLK: Alienware m15 R5 (Ryzen + NVIDIA), gaming/general-purpose laptop.
{
  pkgs,
  zenKernel,
  lib,

  ...
}:
{
  imports = [
    ../../modules/nixos
    (import ./disko.nix { })
    ./hardware.nix
  ];

  freyix.desktop.enable = true;
  freyix.gaming.enable = true;
  freyix.nvidia.enable = true;
  freyix.eac.enable = true;

  networking.hostName = "MoLK";
  time.timeZone = "America/Los_Angeles";

  # --- boot / kernel ---
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    configurationLimit = 20;
  };
  boot.kernelPackages = pkgs.linuxPackagesFor zenKernel;
  boot.kernelParams = [
    "loglevel=3"
    "nvme_core.default_ps_max_latency_us=0" # disable APST: stops drive from sleeping into I/O errors
    "nvme_core.io_timeout=255" # tolerate slow wakes instead of failing the I/O )(if previous line is ineffective)
    "sysctl.kernel.kexec_load_disabled=1"
  ];

  hardware.cpu.amd.updateMicrocode = true;
  services.flatpak.enable = true;
  services.openssh.enable = true;

  # --- EAC extras ---
  environment.systemPackages = [ pkgs.sbctl ];
  nixpkgs.config.nvidia.acceptLicense = true;

  eacnix = {
    enable = true;
    vendor = "bazzite";
    nvidia.enable = true; # needs freyix.nvidia (already on)
    boot.addToBootOrder = true;
  };

  systemd.services.easyanticheat = {
    description = "Easy Anti-Cheat Linux v2 Service";
    after = [ "network.target" ];
    unitConfig = {
      ConditionPathExists = "/var/lib/easyanticheat/easyanticheat_service";
    };
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.steam-run}/bin/steam-run /var/lib/easyanticheat/easyanticheat_service";
      Restart = "on-failure";
    };
  };

}
