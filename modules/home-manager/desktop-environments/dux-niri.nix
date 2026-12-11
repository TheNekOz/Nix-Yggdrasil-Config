# Dux shell + Niri compositor desktop environment (home-manager side)
#
# Import this from a home configuration to use the Dux + Niri stack:
#   inputs.self.homeManagerModules.dux-niri
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  imports = [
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

  # Niri configuration
  xdg.configFile."niri/config.kdl".source = ../../../home-manager/oz/config/niri/config.kdl;

  # Wallpaper daemon used alongside Dux
  xdg.configFile."neowall/config.vibe".text = ''
    default {
        shader cross_galactic_ocean.glsl
    }
  '';
}
