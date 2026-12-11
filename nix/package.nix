{
  lib,
  stdenvNoCC,
  makeWrapper,
  writeText,
  qt6,
  brightnessctl,
  ddcutil,
  hyprsunset,
  cliphist,
  wl-clipboard,
  libqalculate,
  hyprpicker,
  grim,
  wf-recorder,
  pulseaudio,
  libnotify,
  xdg-utils,
  kdePackages,
  unicode-emoji,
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
    awk -F'; fully-qualified *# ' 'NF == 2 && $2 !~ /skin tone/ { split($2, a, " "); e = a[1]; sub(/^[^ ]+ E[0-9.]+ /, "", $2); print e "\t" $2 }' \
      ${unicode-emoji}/share/unicode/emoji/emoji-test.txt > src/launcher/emoji.tsv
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
        ${quickshell}/bin/qs ipc -p "\$share/settings.qml" call settings raise >/dev/null 2>&1 && exit 0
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
            cliphist
            wl-clipboard
            libqalculate
            hyprpicker
            grim
            wf-recorder
            pulseaudio
            libnotify
            xdg-utils
            kdePackages.kdialog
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
