{
  den.aspects.tower.nixos = {
    services.tuned = {
      enable = true;
      ppdSettings.profiles = {
        power-saver = "powersave";
        balanced = "desktop";
        performance = "latency-performance";
      };
    };
  };
}
