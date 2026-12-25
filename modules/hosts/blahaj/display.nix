let
  # the rx 7800 xt and odyssey g52a flicker at the preferred 165 hz
  mode = {
    width = 2560;
    height = 1440;
    refresh = 144.0;
  };
in
{
  den.aspects.blahaj = {
    nixos = {
      boot.kernelParams = [
        "video=${toString mode.width}x${toString mode.height}@${toString (builtins.floor mode.refresh)}"
      ];
      hardware.amdgpu.overdrive.enable = true;

      # default power cap is 220w; card is rated for 280w
      services.lact = {
        enable = true;
        settings = {
          version = 7;
          daemon = {
            log_level = "info";
            admin_group = "wheel";
          };
          gpus."1002:747E-1DA2:475A-0000:0b:00.0" = {
            power_cap = 280.0;
            max_core_clock = 2475;
          };
        };
      };
    };

    homeManager.programs.niri.settings.outputs."DP-2" = {
      inherit mode;
      scale = 1.0;
      variable-refresh-rate = "on-demand";
    };
  };
}
