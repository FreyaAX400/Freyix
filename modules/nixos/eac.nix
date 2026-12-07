# This module intends to add support for EACv2 games the goal of separating it is so that it does not pollute the core gaming.nix module
{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.freyix.eac;
in
{
  options.freyix.eac.enable = lib.mkEnableOption "EACv2 support";
  config = lib.mkIf cfg.enable {
    # --- EACv2 rules and nix ld required for EACv2 games to run ---
    # NOTE only game tested and verified functional is fortnite as of 2026-12-06 FUNCTIONALITY IS NOT GAURANTEED GAME UPDATES MAY OCCUR THAT BREAK COMPAT I CANNOT FIX THESE PROBLEMS!!!

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc
        zlib
        fuse3
        icu
        nss
        openssl
        curl
        expat
        libGL
        vulkan-loader
        gtk3
        gdk-pixbuf
      ];
    };

    systemd.tmpfiles.rules = [
      "L+ /usr/bin/umu-run - - - - ${pkgs.umu-launcher}/bin/umu-run"
      "d /usr/lib/systemd 0755 root root -"
      "L+ /usr/lib/systemd/system - - - - /run/systemd/system"
      "d /usr/local/bin 0755 root root -"
    ];

    # --- EAC v2 sysd service bs for daddy epic to spank my laptop with ---
    systemd.sockets.easyanticheat_eos = {
      description = "Easy Anti-Cheat (Epic Online Services) - starts the anti-cheat service when a protected game launches";
      documentation = [ "https://easy.ac" ];
      wantedBy = [ "sockets.target" ];
      socketConfig = {
        ListenSequentialPacket = "@easyanticheat_eos";
      };
    };

    systemd.services.easyanticheat_eos = {
      description = "Easy Anti-Cheat (Epic Online Services)";
      documentation = [ "https://easy.ac" ];
      requires = [ "easyanticheat_eos.socket" ];
      unitConfig = {
        StartLimitIntervalSec = 10;
        StartLimitBurst = 20;
      };
      serviceConfig = {
        ExecStart = "/usr/local/bin/easyanticheat_eos";
        Type = "notify";
        NotifyAccess = "main";
        NonBlocking = true;
        TimeoutStartSec = 10;
        Environment = "EAC_MODE_SERVICE=1";
      };
    };

    systemd.targets.sockets.upholds = [ "easyanticheat_eos.socket" ];
  };
}
