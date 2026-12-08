# Odin - Self-built desktop
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  # You can import other NixOS modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/nixos):
    # inputs.self.nixosModules.example
    #
    # Or modules from other flakes (such as nixos-hardware):
    # inputs.hardware.nixosModules.common-cpu-amd
    # inputs.hardware.nixosModules.common-ssd

    # You can also split up your configuration and import pieces of it here:
    ../configuration.nix # Shared defaults
    ./hardware-configuration.nix
    ../desktop.nix
    ./users.nix

    # Modules
    inputs.home-manager.nixosModules.home-manager
  ];

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # Add overlays your own flake exports (from overlays and pkgs dir):
      inputs.self.overlays.additions
      inputs.self.overlays.modifications
      inputs.self.overlays.unstable-packages

      # CachyOS Kernel Overlay (Add this line)
      inputs.nix-cachyos-kernel.overlays.pinned


      # You can also add overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;
    };
  };
  # Apply Kernel specific to this hardware (Zen3)
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto;
  nix = {
    settings = {
      # Enable flakes and new 'nix' command
      experimental-features = "nix-command flakes";
      # Opinionated: disable global registry
      flake-registry = "";
      system-features = [ "gccarch-x86-64-v3" "big-parallel" ];
    };
    # Opinionated: disable channels
    channel.enable = false;
  };

  # Networking
  networking.networkmanager.enable = true;
  networking.hostName = "odin";
  networking.hostId = "20d6209c"; # Random 8-character hex string

  # Hardware
  hardware.bluetooth.enable = true;

  # Services
  services.tuned.enable = true;

  # Nvidia
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics.enable = true;
  hardware.nvidia = {
      # Nødvendig for de fleste moderne Wayland/X11-oppsett
      modesetting.enable = true;

      # Slå på strømstyring (valgfritt, men anbefalt for bærbare eller ved dvalemodus)
      powerManagement.enable = false;
      powerManagement.finegrained = false;

      # Bruk NVIDIAs åpne kildekodedriver (Turing-arkitektur eller nyere, f.eks. GTX 1660 / RTX 20-serie og oppover)
      # Sett til false hvis du har eldre kort som GTX 1080 eller eldre
      open = true;

      # Aktiver kontrollpanelet til Nvidia
      nvidiaSettings = true;

      # Velg stabil driverpakke
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };

  # AppImage
  programs.appimage.enable = true;
  programs.appimage.binfmt = true;

  # Noctalia Greeter
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
        path = pkgs.bibata-cursors;
      };
    };
  };
  environment.systemPackages = [
  ];

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "26.05";
}
