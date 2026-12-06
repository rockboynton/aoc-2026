{
  description = "Advent of Code 2026 in Gleam and Rust";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay.url = "github:oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, flake-utils, rust-overlay }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ rust-overlay.overlays.default ];
        };
        rust = pkgs.rust-bin.selectLatestNightlyWith (toolchain:
          toolchain.default.override {
            extensions = [ "rust-src" "rust-analyzer" ];
          });
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.gleam # compiler, build tool, formatter, and LSP (`gleam lsp`)
            pkgs.beamPackages.erlang # BEAM runtime, the default Gleam target
            pkgs.beamPackages.rebar3 # needed by Gleam to build some Erlang deps
            pkgs.watchexec # re-run tests on save: watchexec -e gleam gleam test
            pkgs.rumdl
            rust
          ];
        };

        formatter = pkgs.nixpkgs-fmt;
      });
}
