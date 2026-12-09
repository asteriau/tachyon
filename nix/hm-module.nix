self:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.tachyon;
  json = pkgs.formats.json { };
  system = pkgs.stdenv.hostPlatform.system;
in
{
  options.programs.tachyon = {
    enable = lib.mkEnableOption "Tachyon, a Quickshell shell for Hyprland";

    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${system}.default;
      defaultText = lib.literalExpression "tachyon.packages.\${system}.default";
      description = "The Tachyon package.";
    };

    settings = lib.mkOption {
      inherit (json) type;
      default = { };
      example = {
        theme = "light";
        wsShown = 6;
      };
      description = ''
        Starting values for ~/.config/tachyon/shell.json. Only written when the
        file doesn't exist yet, so the settings app can still change it.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      cfg.package
      self.packages.${system}.fonts
    ];

    fonts.fontconfig.enable = true;

    home.activation.tachyonSettings = lib.mkIf (cfg.settings != { }) (
      lib.hm.dag.entryBetween [ "reloadSystemd" ] [ "writeBoundary" ] ''
        conf="${config.xdg.configHome}/tachyon/shell.json"
        if [ ! -e "$conf" ]; then
          run mkdir -p "$(dirname "$conf")"
          run install -m644 ${json.generate "shell.json" cfg.settings} "$conf"
        fi
      ''
    );

    systemd.user.services.tachyon = {
      Unit = {
        Description = "Tachyon shell";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${cfg.package}/bin/tachyon";
        Restart = "on-failure";
        KillMode = "process";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
