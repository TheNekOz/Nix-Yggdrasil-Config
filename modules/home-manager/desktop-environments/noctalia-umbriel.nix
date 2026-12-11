# Noctalia shell + Umbriel compositor desktop environment (home-manager side)
#
# Import this from a home configuration to use the Noctalia + Umbriel stack:
#   inputs.self.homeManagerModules.noctalia-umbriel
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  imports = [
    inputs.noctalia.homeModules.default
    inputs.umbriel.homeModules.default
  ];

  programs.noctalia.enable = true;

  programs.umbriel = {
    enable = true;
    settings = ../../../home-manager/oz/config/umbriel/config.toml;
  };
}
