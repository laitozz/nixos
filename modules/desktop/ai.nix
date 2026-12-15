{ den, ... }: {
  sw.ai = {
    includes = [ (den.provides.unfree [
      "claude-code"
    ])];
    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        claude-code
        uv # needed for fcc
      ];
    };
  };
}
