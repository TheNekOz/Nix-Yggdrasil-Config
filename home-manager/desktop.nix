# Shared desktop configuration for all home configurations.
#
# The actual desktop environment is chosen per user by importing one of:
#   inputs.self.homeManagerModules.dux-niri
#   inputs.self.homeManagerModules.noctalia-umbriel
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  nixpkgs.overlays = [
    inputs.self.overlays.unstable-packages
  ];
  nixpkgs.config = {
    allowUnfree = true;
  };

  services.udiskie = {
    enable = true;
    automount = false; # Automatically mount newly plugged-in drives
    notify = true; # Show desktop notifications on mount/unmount
    tray = "auto"; # Show a system tray icon if a tray is available
  };
}
