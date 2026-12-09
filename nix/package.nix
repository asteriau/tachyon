{
  lib,
  stdenvNoCC,
  makeWrapper,
  writeText,
  qt6,
  brightnessctl,
  ddcutil,
  hyprsunset,
  quickshell,
  fonts,
  extraRuntimeInputs ? [ ],
}:
let
  fontsConf = writeText "tachyon-fonts.conf" ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
      <dir>${fonts}/share/fonts</dir>
      <cachedir prefix="xdg">tachyon/fontconfig</cachedir>
    </fontconfig>
  '';
in
stdenvNoCC.mkDerivation {
  pname = "tachyon";
  version = "0-unstable";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = ../src;
  };

  nativeBuildInputs = [
    makeWrapper
    qt6.qtshadertools
  ];

  dontWrapQtApps = true;

  buildPhase = ''
    runHook preBuild
    for f in src/shaders/*.frag; do
      qsb --qt6 -o "$f.qsb" "$f"
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/tachyon $out/libexec
    cp -r src/. $out/share/tachyon/

    cat > $out/libexec/tachyon <<SH
    #!${stdenvNoCC.shell}
    share=$out/share/tachyon
    mkdir -p "\''${XDG_CONFIG_HOME:-\$HOME/.config}/tachyon"
    case "\''${1-}" in
      settings)
        shift
        if [ ! -f "\$share/settings.qml" ]; then echo "settings: not built yet" >&2; exit 1; fi
        exec ${quickshell}/bin/qs -p "\$share/settings.qml" "\$@" ;;
      *) exec ${quickshell}/bin/qs -p "\$share/shell.qml" "\$@" ;;
    esac
    SH
    chmod +x $out/libexec/tachyon

    makeWrapper $out/libexec/tachyon $out/bin/tachyon \
      --set FONTCONFIG_FILE ${fontsConf} \
      --set TACHYON_SHARE $out/share/tachyon \
      --set TACHYON_BIN $out/bin/tachyon \
      --prefix PATH : ${
        lib.makeBinPath (
          [
            brightnessctl
            ddcutil
            hyprsunset
          ]
          ++ extraRuntimeInputs
        )
      }

    runHook postInstall
  '';

  meta = {
    description = "A Quickshell shell for Hyprland";
    homepage = "https://github.com/asteriau/tachyon";
    mainProgram = "tachyon";
    platforms = lib.platforms.linux;
  };
}
