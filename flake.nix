{
  description = "Advent of Code 2026 in Gleam";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.gleam # compiler, build tool, formatter, and LSP (`gleam lsp`)
            pkgs.beamPackages.erlang # BEAM runtime, the default Gleam target
            pkgs.beamPackages.rebar3 # needed by Gleam to build some Erlang deps
            pkgs.watchexec # re-run tests on save: watchexec -e gleam gleam test
          ];
        };

        formatter = pkgs.nixpkgs-fmt;
      });
}
