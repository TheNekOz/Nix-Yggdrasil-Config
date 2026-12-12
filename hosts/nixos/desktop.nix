# Shared desktop configuration for all hosts.
#
# The actual desktop environment is chosen per host by importing one of:
#   inputs.self.nixosModules.dux-niri
#   inputs.self.nixosModules.noctalia-umbriel
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  imports = [
    inputs.nix-flatpak.nixosModules.nix-flatpak
  ];

  services.xserver.xkb = {
    layout = "no";
    variant = ""; # La stå tom for standard, eller f.eks. "nodeadkeys"
  };

  # Storage
  services.btrfs.autoScrub.enable = true;

  # Disk Utilities
  services.devmon.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # PAM and Key
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  # GPU
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Controllers
  hardware.uinput.enable = true;
  hardware.xpadneo.enable = true;
  hardware.xone.enable = true;
  hardware.steam-hardware.enable = true;

  fonts.packages = with pkgs; [
    monaspace
    atkinson-hyperlegible-next
    atkinson-hyperlegible-mono
    serenityos-emoji-font
    envypn-font
  ];

  # Shared desktop applications and utilities
  environment.systemPackages = with pkgs; [
    desktop-file-utils
    kdePackages.kdialog
    zenity
    wl-clipboard
    glib
    steam-run
    appimage-run
    jstest-gtk
    kdePackages.kdeconnect-kde
    kdePackages.partitionmanager
    gnome-disk-utility

    # ROM/disc-image thumbnails for Luciole (freedesktop thumbnailer).
    # The Properties tab and custom columns are Nautilus/Dolphin-only.
    rom-properties
  ];
}
