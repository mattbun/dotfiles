{ config, lib, pkgs, ... }:
let
  cfg = config.services.swaybg;
in
{
  options.services.swaybg = {
    enable = lib.mkEnableOption "swaybg";

    color = lib.mkOption {
      type = lib.types.str;
      default = config.colorScheme.palette.base00;
    };

    image = lib.mkOption {
      type = lib.types.path;
      description = "A path to a file to an image to use as background or a color in '#RRGGBB' format";
    };

    mode = lib.mkOption {
      type = lib.types.str;
      description = "Scaling mode for the background if using an image, either 'stretch', 'fill', 'fit', 'center', or 'tile'";
      default = "center";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.user.services.swaybg = {
      Service = {
        ExecStart = "${pkgs.swaybg}/bin/swaybg"
          + lib.optionalString (cfg.color != null) " --color ${cfg.color}"
          + lib.optionalString (cfg.image != null) " --image ${cfg.image}"
          + lib.optionalString (cfg.mode != null) " --mode ${cfg.mode}";
        Restart = "always";
        RestartSec = "10";
      };

      Install.WantedBy = [ config.wayland.systemd.target ];

      Unit = {
        ConditionEnvironment = "WAYLAND_DISPLAY";
        Description = "swaybg";
        PartOf = [ config.wayland.systemd.target ];
        After = [ config.wayland.systemd.target ];
      };
    };
  };
}
