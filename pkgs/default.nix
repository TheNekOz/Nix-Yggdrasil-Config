# Custom packages, that can be defined similarly to ones from nixpkgs
# You can build them using 'nix build .#example'
pkgs: {
  # example = pkgs.callPackage ./example { };
  neowall = pkgs.callPackage ./neowall.nix { };
  rom-properties = pkgs.callPackage ./rom-properties.nix { };
  longshot = pkgs.callPackage ./longshot { };
}
