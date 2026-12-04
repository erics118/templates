{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    crane.url = "github:ipetkov/crane";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [ inputs.treefmt-nix.flakeModule ];

      perSystem =
        {
          pkgs,
          lib,
          config,
          ...
        }:
        {
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              config.treefmt.build.wrapper
              rustc
              cargo
              rustfmt
              clippy
              rust-analyzer
            ];

            RUST_BACKTRACE = "1";
          };

          # build, test, and clippy the crate once cargo init has made one
          checks = lib.optionalAttrs (builtins.pathExists ./Cargo.toml) (
            let
              craneLib = inputs.crane.mkLib pkgs;
              commonArgs = {
                src = craneLib.cleanCargoSource ./.;
                strictDeps = true;
              };
              # the third-party crates, built once for every check below
              cargoArtifacts = craneLib.buildDepsOnly commonArgs;
            in
            {
              crate = craneLib.buildPackage (commonArgs // { inherit cargoArtifacts; });
              clippy = craneLib.cargoClippy (
                commonArgs
                // {
                  inherit cargoArtifacts;
                  cargoClippyExtraArgs = "--all-targets -- --deny warnings";
                }
              );
            }
          );

          treefmt = {
            projectRootFile = "flake.nix";
            settings = {
              excludes = [ "target/**" ];
            };
            programs = {
              nixfmt.enable = true;
              nixfmt.strict = true;
              rustfmt.enable = true;
              taplo.enable = true;
            };
          };

          formatter = config.treefmt.build.wrapper;
        };
    };
}
