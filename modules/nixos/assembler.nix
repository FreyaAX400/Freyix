# Assemler is a service designedfor Hyperion it enables harmonia and nix-fast-build
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.assembler;
in
{
  options.freyix.assembler.enable = lib.mkEnableOption "assembler support";

  config = lib.mkIf cfg.enable {
    services.harmonia.enable = true;

    environment.systemPackages = with pkgs; [
      harmonia
      nix-fast-build
    ];
  };
}
