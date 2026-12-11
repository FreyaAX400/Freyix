# Nixpkgs packaging, reviewing, and contribution tooling.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.nixpkgs-dev;
in
{
  options.freyix.nixpkgs-dev = {
    enable = lib.mkEnableOption "Nixpkgs development and PR review tooling";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      # PR review & build verification
      nixpkgs-review
      nix-output-monitor
      gh
      delta
      glow

      # Packaging & formatting
      nix-init
      nix-update
      nixfmt
    ];
  };
}
