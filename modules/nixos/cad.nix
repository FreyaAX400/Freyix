# CAD/3D printing tools (Slicer CAD software potential for other things note unfree packages will be used)
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.cad;

  plasticityUnpatched = pkgs.plasticity.overrideAttrs (old: {
    dontPatchELF = true;
    dontStrip = true;
    nativeBuildInputs = lib.filter (p: (p.name or "") != "auto-patchelf-hook") (
      old.nativeBuildInputs or [ ]
    );
  });

  plasticityFHS = pkgs.buildFHSEnv {
    name = "Plasticity";
    targetPkgs =
      p: with p; [
        alsa-lib
        at-spi2-atk
        at-spi2-core
        atk
        cairo
        cups
        dbus
        expat
        fontconfig
        freetype
        gdk-pixbuf
        glib
        gtk3
        libdrm
        libgbm
        libglvnd
        libnotify
        libpulseaudio
        libuuid
        libx11
        libxcb
        libxcomposite
        libxcursor
        libxdamage
        libxext
        libxfixes
        libxi
        libxkbcommon
        libxrandr
        libxrender
        libxscrnsaver
        libxshmfence
        libxtst
        mesa
        nspr
        nss
        pango
        systemd
        vulkan-loader
        wayland
        zlib
      ];
    runScript = pkgs.writeShellScript "plasticity-run" ''
      export LD_LIBRARY_PATH="${plasticityUnpatched}/lib/Plasticity:${plasticityUnpatched}/lib/Plasticity/resources/app.asar.unpacked/.webpack/renderer''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
      exec "${plasticityUnpatched}/lib/Plasticity/Plasticity" --no-sandbox --ozone-platform=wayland "$@"
    '';
    extraInstallCommands = ''
      mkdir -p $out/share
      cp -r ${plasticityUnpatched}/share/* $out/share/ || true
      if [ -f $out/share/applications/plasticity.desktop ]; then
        substituteInPlace $out/share/applications/plasticity.desktop \
          --replace-fail "${plasticityUnpatched}/bin/Plasticity" "$out/bin/Plasticity"
      fi
    '';
  };
in
{
  options.freyix.cad.enable = lib.mkEnableOption "cad support";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      orca-slicer
      plasticityFHS
    ];
  };
}
