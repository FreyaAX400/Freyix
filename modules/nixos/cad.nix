# CAD/3D printing tools (Slicer CAD software potential for other things note unfree packages will be used)
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.freyix.cad;

  plasticityUnpatched = pkgs.stdenv.mkDerivation {
    pname = "plasticity-unpatched";
    version = "26.2.4";
    src = pkgs.fetchurl {
      url = "https://github.com";
      hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="; # Replace with the real hash on first build
    };

    dontUnpack = true;
    dontPatchELF = true;
    dontStrip = true;

    nativeBuildInputs = [ pkgs.dpkg ];

    installPhase = ''
      mkdir -p $out
      dpkg-deb -x $src $out
    '';
  };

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
        libxcb
        libxkbcommon
        mesa
        nspr
        nss
        pango
        systemd
        vulkan-loader
        wayland
        xorg.libX11
        xorg.libXcomposite
        xorg.libXcursor
        xorg.libXdamage
        xorg.libXext
        xorg.libXfixes
        xorg.libXi
        xorg.libXrandr
        xorg.libXrender
        xorg.libXscrnsaver
        xorg.libXtst
        xorg.libxshmfence
        zlib
      ];
    runScript = "${plasticityUnpatched}/usr/lib/Plasticity/Plasticity --no-sandbox --ozone-platform=wayland";
    extraInstallCommands = ''
      mkdir -p $out/share
      cp -r ${plasticityUnpatched}/usr/share/* $out/share/ || true
      if [ -f $out/share/applications/plasticity.desktop ]; then
        substituteInPlace $out/share/applications/plasticity.desktop \
          --replace-fail "/usr/lib/Plasticity/Plasticity" "$out/bin/Plasticity"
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
