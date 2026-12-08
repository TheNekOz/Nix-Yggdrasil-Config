{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  users.users = {
    oz = {
      isNormalUser = true;
      extraGroups = [ "wheel" "networkmanager" "audio" "video" "input" ];
      initialPassword = "yggdrasil"; # Initial password, change to new password upon fresh account creation.
    };
  };

  home-manager = {
    useGlobalPkgs = false;
    useUserPackages = true;

    # Pass flake inputs into home.nix (already set on your nixosSystem via specialArgs)
    extraSpecialArgs = {
      inherit inputs;
    };

    nixpkgs.config = {
      allowUnfree = true;
    };

    # User configs
    users.oz = ./home-manager/oz/home.nix;
  };
}
