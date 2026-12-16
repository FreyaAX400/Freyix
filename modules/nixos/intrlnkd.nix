# cells interlinked within one stem
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.intrlnkd;
in
{
  options.freyix.intrlnkd.enable = lib.mkEnableOption "intrlnkd support";

  config = lib.mkIf cfg.enable {
    services.thinkfan = {
      enable = true;
      levels = [
        [
          0
          0
          45
        ]
        [
          2
          43
          52
        ]
        [
          4
          50
          60
        ]
        [
          7
          58
          70
        ]
        [
          "level disengaged"
          68
          32767
        ]
      ];
    };
  };
}
