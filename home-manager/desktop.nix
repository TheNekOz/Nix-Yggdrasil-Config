# Desktop Environment Configuration
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  imports = [
    # If you want to use modules your own flake exports (from modules/home-manager):
    # inputs.self.homeManagerModules.example

    # Or modules exported from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModules.default

    # You can also split up your configuration and import pieces of it here:
    # ./nvim.nix
    inputs.dms.homeModules.dank-material-shell
    inputs.dms-plugin-registry.homeModules.default
  ];
  programs.dank-material-shell = {
      enable = true;
      plugins = {
        # Simply enable plugins by their ID (from the registry)
        dockerManager.enable = true;
        bongoCat.enable = true;
        catWidget.enable = true;
        mediaPlayer.enable = true;
        dankKDEConnect.enable = true;
        calculator.enable = true;
        emojiLauncher.enable = true;
        dmsThemeSync.enable = true;
        displayManager.enable = true;
        discordVoice.enable = true;
        dankGifSearch.enable = true;
        flatpakUpdates.enable = true;
      };
  };
  nixpkgs.overlays = [
    inputs.self.overlays.unstable-packages
  ];
  nixpkgs.config = {
    allowUnfree = true;
  };
  xdg.configFile."niri/config.kdl".source = ./oz/config/niri/config.kdl;
  services.udiskie = {
    enable = true;
    automount = false;   # Automatically mount newly plugged-in drives
    notify = true;      # Show desktop notifications on mount/unmount
    tray = "auto";      # Show a system tray icon if a tray is available
  };

  xdg.configFile."neowall/config.vibe".text = ''
      default {
          shader cross_galactic_ocean.glsl
      }
    '';
  xdg.configFile."umbriel/config.toml".source = ./oz/config/umbriel/config.toml;
}
