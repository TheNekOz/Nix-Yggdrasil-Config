# Dux shell + Niri compositor desktop environment (NixOS side)
#
# Import this from a host to use the Dux + Niri stack:
#   inputs.self.nixosModules.dux-niri
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  imports = [
    inputs.dms.nixosModules.dank-material-shell
    inputs.dms-plugin-registry.nixosModules.default
    inputs.dux-greeter.nixosModules.default
  ];

  # Portals used by Niri/Dux
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-wlr
      kdePackages.xdg-desktop-portal-kde
      xdg-desktop-portal-gtk
    ];
  };

  # Desktop Environment
  services.greetd.enable = true;
  programs.dms-greeter = {
    enable = true;
    compositor.name = "niri";
  };

  programs.niri.enable = true;
  programs.dank-material-shell = {
    enable = true;
    systemd = {
      enable = false; # Systemd service for auto-start
      restartIfChanged = true; # Auto-restart dms.service when dms-shell changes
    };
    # Core features
    enableSystemMonitoring = true; # System monitoring widgets
    enableVPN = true; # VPN management widget
    enableDynamicTheming = true; # Wallpaper-based theming (matugen)
    enableAudioWavelength = true; # Audio visualizer (cava)
    enableCalendarEvents = true; # Calendar integration (khal)
  };

  # Packages
  environment.systemPackages = let
    python = with pkgs; [
      python3
      gobject-introspection
      (python3.withPackages (ps: with ps; [
        pygobject3
        pywayland
      ]))
    ];
    ruby = with pkgs; [
      rubyPackages.glib2
    ];
    de = with pkgs; [
      unstablePkgs.dux-files
      unstablePkgs.dux-search
      unstablePkgs.dux-calendar
      unstablePkgs.dux-gop
      unstablePkgs.matugen # required for Dux Shell's dynamic wallpaper-based theming
      inputs.niri-shot.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
    misc = with pkgs; [
      xwayland-satellite
      neowall
      libappindicator-gtk3 # Dux Shell
      bubblewrap # Required for Dux Files thumbnail sandboxing
      evtest # Bongo Cat
      libinput # Bongo Cat
    ];
  in lib.flatten [
    python
    ruby
    de
    misc
  ];
}
