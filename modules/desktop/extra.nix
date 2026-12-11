{ den, ... }: {
  sw.extra.includes = [ (den.provides.unfree [
    "beeper"
  ])];
  sw.extra.nixos = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      # Social
      tg
      beeper
      thunderbird
    ];
  };
}
