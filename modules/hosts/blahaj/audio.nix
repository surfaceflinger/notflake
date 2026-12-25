{
  den.aspects.blahaj.nixos = {
    services.pipewire = {
      extraConfig = {
        client."99-resample"."stream.properties"."resample.quality" = 10;
        pipewire."99-allowed-rates"."context.properties"."default.clock.allowed-rates" = [ 48000 ];
        pipewire-pulse."99-resample"."stream.properties"."resample.quality" = 10;
      };
      wireplumber.extraConfig."99-e205u"."monitor.alsa.rules" = [
        {
          matches = [ { "device.name" = "alsa_card.usb-Superlux_digit_Superlux_E205U-00"; } ];
          actions.update-props."api.alsa.soft-mixer" = true;
        }
      ];
    };
  };
}
