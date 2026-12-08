# AppImage execution support with binfmt registration and common runtime libraries.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.appimage;
in
{
  options.freyix.appimage.enable = lib.mkEnableOption "AppImage execution support";

  config = lib.mkIf cfg.enable {
    programs.appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override {
        extraPkgs =
          pkgs: with pkgs; [
            libgpg-error
            libgcrypt
            vulkan-loader
            gtk3
            nss
            alsa-lib
            python3
          ];
      };
    };
  };
}
