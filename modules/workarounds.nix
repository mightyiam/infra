{
  nixos.modules = {
    base = {
      # https://github.com/NixOS/nixpkgs/issues/263289
      environment.defaultPackages = [];
    };
    pc = {
      stylix.targets = {
        # https://github.com/nix-community/stylix/discussions/2232
        gtksourceview.enable = false;
      };
    };
  };
  homeManager.modules = {
    base = {
      # https://github.com/nix-community/stylix/discussions/2232
      stylix.targets = {
        gtksourceview.enable = false;

        # https://github.com/nix-community/stylix/issues/2582
        river.enable = false;
      };

      # 2026-05-27: found that cursor was not present in entire screen sharing.
      # This seems to workaround that.
      wayland.windowManager.hyprland.settings.config.cursor.no_hardware_cursors = 1;
    };
  };

  perSystem = {
    nixpkgs.overlays = [
    ];
  };
}
