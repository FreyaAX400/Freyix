# CAD/3D printing tools (Slicer CAD software potential for other things note unfree packages will be used)
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.cad;
  plasticityWayland = pkgs.plasticity.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
    postFixup = (old.postFixup or "") + ''
      wrapProgram $out/bin/Plasticity \
        --add-flags "--ozone-platform=wayland" \
        --prefix LD_LIBRARY_PATH : "${
          lib.makeLibraryPath [
            pkgs.libglvnd
            pkgs.mesa
            pkgs.vulkan-loader
          ]
        }"
    '';
  });
in
{
  options.freyix.cad.enable = lib.mkEnableOption "cad support";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      orca-slicer
      plasticityWayland
    ];

  };
}
