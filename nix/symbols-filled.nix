{
  runCommand,
  python3,
  material-symbols,
}:
let
  py = python3.withPackages (ps: [
    ps.fonttools
    ps.skia-pathops
  ]);
  src = "${material-symbols}/share/fonts/truetype/MaterialSymbolsRounded[FILL,GRAD,opsz,wght].ttf";
in
runCommand "tachyon-symbols-filled" { } ''
  d=$out/share/fonts/truetype
  mkdir -p $d
  ${py}/bin/python3 ${./symbols-filled.py} "${src}" $d/TachyonSymbolsFill20.ttf 20
  ${py}/bin/python3 ${./symbols-filled.py} "${src}" $d/TachyonSymbolsFill40.ttf 40
''
