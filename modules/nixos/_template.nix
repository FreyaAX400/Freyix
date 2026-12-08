# reference template for nix modules
# Description of what this module configures.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.MODULE_NAME;
in
{
  options.freyix.MODULE_NAME.enable = {
    enable = lib.mkEnableOption "MODULE_NAME support";
  };

  config = lib.mkIf cfg.enable {
    # Module configuration goes here
  };
}
