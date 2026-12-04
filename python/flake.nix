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
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [ inputs.treefmt-nix.flakeModule ];

      perSystem =
        { pkgs, config, ... }:
        let
          python = pkgs.python314;
        in
        {
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              config.treefmt.build.wrapper
              python
              uv
              basedpyright
              ruff
            ];

            # uv uses the python above instead of its own installs or downloads
            UV_PYTHON = "${python}/bin/python";
            UV_PYTHON_DOWNLOADS = "never";

            # manylinux wheels load libstdc++ and zlib, which the nix python can't find on its own
            # prepended, so an inherited LD_LIBRARY_PATH still works
            shellHook = pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
              export LD_LIBRARY_PATH="${
                pkgs.lib.makeLibraryPath [
                  pkgs.stdenv.cc.cc.lib
                  pkgs.zlib
                ]
              }''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
            '';
          };

          treefmt = {
            projectRootFile = "flake.nix";
            settings = {
              excludes = [
                ".venv/**"
                "dist/**"
                "build/**"
              ];
            };
            programs = {
              nixfmt.enable = true;
              nixfmt.strict = true;
              ruff-check.enable = true;
              ruff-format.enable = true;
              taplo = {
                enable = true;
                # uv's pyproject.toml layout, which taplo otherwise rewrites
                settings.formatting = {
                  indent_string = "    ";
                  array_auto_collapse = false;
                };
              };
            };
          };

          formatter = config.treefmt.build.wrapper;
        };
    };
}
