{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation {
  pname = "google-sans-flex";
  version = "0-unstable-fa826bb";

  src = fetchurl {
    name = "GoogleSansFlex.ttf";
    url = "https://raw.githubusercontent.com/google/fonts/fa826bb2a3e26df8c1bee99351fc0d039aeed7d2/ofl/googlesansflex/GoogleSansFlex%5BROND%2Copsz%2Cslnt%2Cwdth%2Cwght%5D.ttf";
    hash = "sha256-qax3B5iFfV6KxZPO1Csi5Ap8CM7Jgxn5Kw7Mwng6d7o=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 $src $out/share/fonts/truetype/GoogleSansFlex.ttf
    runHook postInstall
  '';

  meta = {
    description = "Google Sans Flex, variable";
    homepage = "https://github.com/google/fonts/tree/main/ofl/googlesansflex";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
}
