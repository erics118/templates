{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, treefmt-nix, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [ treefmt-nix.flakeModule ];

      perSystem =
        { pkgs, config, ... }:
        let
          llvm = pkgs.llvmPackages_22;
        in
        {
          devShells.default = pkgs.mkShell.override { inherit (llvm) stdenv; } {
            # the build inputs of the test check
            inputsFrom = [ config.checks.test ];
            packages = with pkgs; [
              config.treefmt.build.wrapper
              llvm.clang-tools
              llvm.lldb
              cmake-language-server
              just
            ];

            CMAKE_GENERATOR = "Ninja";
          };

          # build the project and run ctest, with every warning an error
          checks.test = llvm.stdenv.mkDerivation {
            name = "cpp-template-test";
            # outside git, nix copies a local build/
            # it clashes with the build/ the cmake hook makes
            src = pkgs.lib.fileset.toSource {
              root = ./.;
              fileset = pkgs.lib.fileset.difference ./. (pkgs.lib.fileset.maybeMissing ./build);
            };
            nativeBuildInputs = with pkgs; [
              cmake
              ninja
            ];
            buildInputs = [ pkgs.doctest ];
            cmakeFlags = [ "-DCMAKE_COMPILE_WARNING_AS_ERROR=ON" ];
            doCheck = true;
            installPhase = "touch $out";
          };

          # just lint, which fails on any clang-tidy warning
          checks.lint = config.checks.test.overrideAttrs (old: {
            name = "cpp-template-lint";
            nativeBuildInputs = old.nativeBuildInputs ++ [
              llvm.clang-tools
              pkgs.just
            ];
            # just lint configures and builds in ./build itself
            dontUseCmakeConfigure = true;
            buildPhase = "just lint";
            doCheck = false;
          });

          treefmt = {
            projectRootFile = "flake.nix";
            settings.excludes = [ "build/**" ];
            programs = {
              # the clang-format the dev shell carries, so the two agree
              clang-format = {
                enable = true;
                package = llvm.clang-tools;
              };
              nixfmt.enable = true;
              nixfmt.strict = true;
              just.enable = true;
            };
          };

          formatter = config.treefmt.build.wrapper;
        };
    };
}
