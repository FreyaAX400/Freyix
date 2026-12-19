# cells interlinked within one stem
{
  config,
  lib,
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
          57
        ]
        [
          7
          55
          63
        ]
        [
          "level disengaged"
          60
          32767
        ]
      ];
    };
  };
}
