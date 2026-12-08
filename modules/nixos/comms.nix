# Matrix (Fractal) Signal Vesktop
# cooms
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.comms;
in
{
  options.freyix.comms.enable = lib.mkEnableOption "comms support";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      signal-desktop
      fractal
      vesktop
    ];

  };
}
