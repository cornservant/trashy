{
  description = "Simple, fast, and featureful alternative to rm and trash-cli written in rust.";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs =
    { self, nixpkgs }:
    let
      eachSystem = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
      eachPkgs = f: eachSystem (system: f nixpkgs.legacyPackages.${system});
    in
    builtins.mapAttrs (_: eachPkgs) {
      formatter = pkgs: pkgs.nixfmt;

      devShells = pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.rustc
            pkgs.cargo
            pkgs.cargo-vet
            pkgs.cargo-audit
            pkgs.rust-analyzer
            pkgs.rustfmt
            pkgs.clippy
          ];
        };
      };

      packages = pkgs: rec {
        default = pkgs.callPackage ./nix/package.nix { };
        trashy = default;
      };
    };
}
