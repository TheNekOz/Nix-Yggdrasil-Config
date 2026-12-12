# Loke - Test VM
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
    inputs.self.nixosModules.noctalia-umbriel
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

  # Apply Kernel specific to this virtual machine
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore; # No LTO to avoid compilation with LTO in case of cache miss

  nix = {
    settings = {
      # Enable flakes and new 'nix' command
      experimental-features = "nix-command flakes";
      # Opinionated: disable global registry
      flake-registry = "";
      system-features = [ "gccarch-x86-64" "big-parallel" "kvm" ];
    };
    # Opinionated: disable channels
    channel.enable = false;
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu.vhostUserPackages = with pkgs; [
      virtiofsd
    ];
  };

  /*
    fileSystems."/mnt/github" = {
      device = "github";
      fsType = "virtiofs";
      options = [ "defaults" ];
    };
  */
  # Networking
  networking.networkmanager.enable = true;
  networking.hostName = "loke";
  networking.hostId = "a3dc6a73"; # Random 8-character hex string

  # Hardware
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true; # Powers on the adapter automatically at startup
    settings = {
      General = {
        Experimental = true; # Enables battery level reporting for Bluetooth devices
        FastConnectable = true;
      };
    };
  };

  # Services
  services.tuned.enable = true;

  # AppImage
  programs.appimage.enable = true;
  programs.appimage.binfmt = true;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "26.05";
}
