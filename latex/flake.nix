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

      perSystem = { pkgs, config, ... }: {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            config.treefmt.build.wrapper
            (texlive.withPackages (ps: [ ps.scheme-full ]))
            texlab
            just
          ];
        };

        treefmt = {
          projectRootFile = "flake.nix";
          programs = {
            nixfmt.enable = true;
            nixfmt.strict = true;
            just.enable = true;
            latexindent.enable = true;
            yamlfmt.enable = true;
          };
          settings.formatter.latexindent.options = [
            "-l=localSettings.yaml"
            # backups and indent.log go in a hidden folder at the repo root
            "-c=.latex-aux/"
          ];
          settings.formatter.yamlfmt.options = [
            "-formatter"
            "retain_line_breaks_single=true"
          ];
        };

        formatter = config.treefmt.build.wrapper;
      };
    };
}
