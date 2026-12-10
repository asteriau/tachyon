{
  description = "A shell that's slightly fast.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    quickshell = {
      url = "github:quickshell-mirror/quickshell/4f508be500dea6e5732cc3d50382a0048b17e7b1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      quickshell,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        google-sans-flex = pkgs.callPackage ./nix/google-sans-flex.nix { };
        symbols-filled = pkgs.callPackage ./nix/symbols-filled.nix { };
        fonts = pkgs.runCommand "tachyon-fonts" { } ''
          d=$out/share/fonts/truetype
          mkdir -p $d
          ln -s ${google-sans-flex}/share/fonts/truetype/GoogleSansFlex.ttf $d/
          ln -s ${pkgs.material-symbols}/share/fonts/truetype/MaterialSymbolsRounded*.ttf $d/
          ln -s ${symbols-filled}/share/fonts/truetype/*.ttf $d/
          ln -s ${pkgs.nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono/JetBrainsMonoNerdFont-*.ttf $d/
        '';
        default = pkgs.callPackage ./nix/package.nix {
          inherit fonts;
          quickshell = quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default;
        };
      });

      devShells = forAll (pkgs: {
        default = pkgs.mkShell {
          packages = [
            quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default
            pkgs.qt6.qtdeclarative
            pkgs.nixfmt
          ];
          QML_IMPORT_PATH = "${pkgs.qt6.qtdeclarative}/lib/qt-6/qml";
          QT_PLUGIN_PATH = "${pkgs.qt6.qtbase}/lib/qt-6/plugins";
        };
      });

      homeManagerModules.default = import ./nix/hm-module.nix self;

      formatter = forAll (pkgs: pkgs.nixfmt-tree);
    };
}
