{lib, ...}: {
  home.gui = hmArgs @ {pkgs, ...}: let
    # https://wiki.hypr.land/configuring/core/monitors/, example:
    #
    # ``` lua
    # hl.monitor({
    #   output = "DP-1",
    #   mode = "3840x2160@120",
    #   scale = 1.0,
    #   position = "auto-right",
    #   vrr = true,
    # })
    # ```
    baseName = "monitors";
    hyprlandConfPath = "${hmArgs.config.xdg.configHome}/hypr/${baseName}.lua";
  in {
    wayland.windowManager.hyprland = {
      extraConfig = ''
        require("${baseName}")
      '';
      settings.bind = [
        {
          _args = [
            "SUPER + b"
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("${lib.getExe pkgs.brightnessctl} set 2%-")'')
          ];
        }
        {
          _args = [
            "SUPER + SHIFT + b"
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("${lib.getExe pkgs.brightnessctl} set 2%+")'')
          ];
        }
      ];
    };
    home = {
      packages = [pkgs.brightnessctl];
      activation.hyprlandStatefulMonitorsFile = hmArgs.lib.hm.dag.entryAfter ["writeBoundary"] ''
        run touch ${hyprlandConfPath}
      '';
    };
  };
}
