# Steam, gamescope session and gamemode.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.gaming;
in
{
  options.freyix.gaming.enable = lib.mkEnableOption "Steam, gamescope and gamemode";

  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
    services.pipewire.alsa.support32Bit = true;

    programs.steam = {
      enable = true;
      gamescopeSession.enable = true;
      remotePlay.openFirewall = false;
    };
    programs.gamemode.enable = true;
    users.users.freyaax400.extraGroups = [ "gamemode" ];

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

    environment.systemPackages = with pkgs; [
      umu-launcher
      (heroic.override {
        extraPkgs =
          p: with p; [
            gamescope
            gamemode
            mangohud
            umu-launcher
          ];
      })
    ];
  };
}
