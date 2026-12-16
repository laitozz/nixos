# NOTE: MUST run the following commands after install for RTK and headroom to work:
# RTK_TELEMETRY_DISABLED=1 \
# rtk init --global --agent claude --auto-patch
#
# headroom mcp install --agent claude
# TODO: add above config declaratively to ~/.claude
{ inputs, ... }:
{
  flake-file.inputs = {
    free-claude-code = {
      url = "path:./modules/packages/_fcc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  sw.fcc.nixos = { pkgs, ... }:
    let
      # NOTE: this can be removed when rtk gets added to nixpkgs
      rtk = pkgs.stdenvNoCC.mkDerivation {
        pname = "rtk";
        version = "0.44.2";

        src = pkgs.fetchurl {
          url = "https://github.com/rtk-ai/rtk/releases/download/v0.44.2/rtk-x86_64-unknown-linux-musl.tar.gz";
          hash = "sha256-2UzCo+V/pTSJK1I1pybn7rdSPyBaX49I+FO/yue+fjM=";
        };

        dontUnpack = true;

        nativeBuildInputs = [
          pkgs.gnutar
          pkgs.gzip
        ];

        installPhase = ''
          mkdir -p $out/bin
          tar -xzf $src -C $out/bin rtk
          chmod +x $out/bin/rtk
        '';

        meta.mainProgram = "rtk";
      };

    in {
      environment.systemPackages = [
        rtk
        pkgs.headroom
        inputs.free-claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
