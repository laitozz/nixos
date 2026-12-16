{
  description = "Free Claude Code packaged with Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
    };

    pyproject-build-systems = {
      url = "github:pyproject-nix/build-system-pkgs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.uv2nix.follows = "uv2nix";
    };

    # Upstream source, not a flake of its own.
    fcc = {
      url = "github:Alishahryar1/free-claude-code";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    pyproject-nix,
    uv2nix,
    pyproject-build-systems,
    fcc,
    ...
  }:

  let
    inherit (nixpkgs) lib;

    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];

    eachSystem = lib.genAttrs systems;

    # hatch-vcs normally obtains this from Git.
    # The source fetched by Nix doesn't contain .git.
    fccVersion =
      if fcc ? shortRev
      then "0.0.0+${fcc.shortRev}"
      else "0.0.0";

    mkPackage = system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # Load the upstream uv workspace.
        workspace = uv2nix.lib.workspace.loadWorkspace {
          workspaceRoot = fcc;
        };

        # Pick an interpreter compatible with requires-python.
        python = lib.head (
          pyproject-nix.lib.util.filterPythonInterpreters {
            inherit (workspace) requires-python;
            inherit (pkgs) pythonInterpreters;
          }
        );

        # Construct the base Python package set.
        pythonBase = pkgs.callPackage pyproject-nix.build.packages {
          inherit python;
        };

        # Convert uv.lock into a Nix overlay.
        overlay = workspace.mkPyprojectOverlay {
          sourcePreference = "wheel";
        };

        # Combine the build-system and project overlays.
        pythonSet = pythonBase.overrideScope (
          lib.composeManyExtensions [
            pyproject-build-systems.overlays.wheel
            overlay

            # hatch-vcs otherwise cannot determine the version
            # because the fetched source does not contain .git.
            (final: prev: {
              "free-claude-code" =
                prev."free-claude-code".overrideAttrs (_: {
                  SETUPTOOLS_SCM_PRETEND_VERSION = fccVersion;
                });
            })
          ]
        );

        # Build the application and its runtime dependencies.
        venv = pythonSet.mkVirtualEnv
          "free-claude-code-env"
          workspace.deps.default;

        # Hide the virtualenv implementation behind an application package.
        mkApplication =
          (pkgs.callPackages pyproject-nix.build.util { }).mkApplication;

      in
        mkApplication {
          inherit venv;
          package = pythonSet."free-claude-code";
        };

  in
  {
    packages = eachSystem (system: {
      default = mkPackage system;
      free-claude-code = mkPackage system;
    });

    apps = eachSystem (system: {
      default = {
        type = "app";
        program =
          "${self.packages.${system}.default}/bin/fcc-server";
      };
    });
  };
}
