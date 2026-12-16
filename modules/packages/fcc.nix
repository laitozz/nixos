{ inputs, ... }:
{
  flake-file.inputs = {
    free-claude-code = {
      url = "path:./modules/packages/_fcc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  sw.fcc.nixos = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.free-claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
