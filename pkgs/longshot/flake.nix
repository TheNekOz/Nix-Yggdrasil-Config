# Standalone flake for Longshot.
#
# Use it on its own:
#   nix build path:./pkgs/longshot
#   nix run   path:./pkgs/longshot -- --help
#   nix shell path:./pkgs/longshot -c longshot --help
#
# Or as an input in another flake:
#   inputs.longshot.url = "path:./pkgs/longshot";   # or git+file://...?dir=pkgs/longshot
#   inputs.longshot.inputs.nixpkgs.follows = "nixpkgs";   # optional
#   # then: inputs.longshot.packages.${system}.default
#
# The derivation itself lives in ./default.nix so this directory can be shared
# as a self-contained flake.
{
  description = "Longshot - static recompilation of a supported console game, built from your own copy";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

  outputs = {
    self,
    nixpkgs,
  }: let
    # The official release is x86_64 Linux only.
    systems = ["x86_64-linux"];
    forAllSystems = nixpkgs.lib.genAttrs systems;
    pkgsFor = system: nixpkgs.legacyPackages.${system};
  in {
    packages = forAllSystems (system: let
      pkgs = pkgsFor system;
      longshot = pkgs.callPackage ./default.nix {};
    in {
      inherit longshot;
      default = longshot;
    });

    apps = forAllSystems (system: {
      default = {
        type = "app";
        program = "${self.packages.${system}.longshot}/bin/longshot";
      };
      longshot = {
        type = "app";
        program = "${self.packages.${system}.longshot}/bin/longshot";
      };
    });

    formatter = forAllSystems (system: (pkgsFor system).alejandra);
  };
}
