{ den, sw, ... }: {
  sw.ai = {
    includes = [ (den.provides.unfree [
      "claude-code"
    ])
      sw.fcc
    ];
    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        claude-code
        opencode
        deepseek-harness
      ];
    };
  };
}
