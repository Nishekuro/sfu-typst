{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    typst = {
      url = "github:typst/typst/v0.15.1";
      flake = false;
    };
    typst-flake = {
      url = "github:typst/typst-flake";
      inputs.typst.follows = "typst";
    };
  };

  outputs = {
    self,
    nixpkgs,
    typst-flake,
    typst,
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};
    src = pkgs.lib.fileset.toSource {
      root = ./.;
      fileset = pkgs.lib.fileset.unions [
        ./lib.typ
        ./titlepage.typ
        ./README.md
        ./SKILL.md
        ./LICENSE
        ./assets
      ];
    };

    asm =
      pkgs.runCommand "typst-sfu" {
        nativeBuildInputs = [typst-flake.packages.${system}.default];
      } ''
        mkdir -p $out/
        cp ${src}/lib.typ       $out/lib.typ
        cp ${src}/titlepage.typ $out/titlepage.typ
        cp ${src}/README.md     $out/README.md
        cp ${src}/SKILL.md      $out/SKILL.md
        cp ${src}/LICENSE       $out/LICENSE
        cp -r ${src}/assets     $out/assets
      '';
  in {
    packages.${system} = {
      default = asm;
      zip =
        pkgs.runCommand "typst-sfu.zip" {
          nativeBuildInputs = with pkgs; [zip];
        } ''
          cp -r ${asm} typst-sfu
          zip -ryX9 -q $out typst-sfu
        '';
      tarXz = {};
    };
  };
}
