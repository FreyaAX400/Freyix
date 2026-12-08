# CAD/3D printing tools (Slicer CAD software potential for other things note unfree packages will be used)
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.cad;
in
{
  options.freyix.cad.enable = lib.mkEnableOption "cad support";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      orca-slicer
      plasticity
    ];

  };
}
