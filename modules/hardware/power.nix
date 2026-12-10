{ hw, ... }: {
  hw.power = { 
    nixos = { pkgs, ... }: {
      powerManagement.enable = true;
      services.thermald.enable = true;
      services.tlp = {
        enable = true;
        settings = {
          CPU_SCALING_GOVERNOR_ON_AC = "performance";
          CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
          CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
          CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";

          START_CHARGE_THRESH_BAT0 = 75;
          STOP_CHARGE_THRESH_BAT0 = 81;
        };
      };
      services.upower.enable = true;

      # Automatic hibernate
      systemd.sleep.settings.Sleep = {
        HibernateDelaySec = "2h";
        SuspendState = "mem";
      };
      services.logind.settings.Login.LidSwitch = "suspend-then-hibernate";
      # IF above doesn't work try https://gist.github.com/mattdenner/befcf099f5cfcc06ea04dcdd4969a221
    };
  };
}
