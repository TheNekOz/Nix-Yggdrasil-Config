# Desktop Config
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
    inputs."nix-flatpak".nixosModules.nix-flatpak
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-wlr
      kdePackages.xdg-desktop-portal-kde
      xdg-desktop-portal-gtk
    ];
  };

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

  # Desktop Environment
  services.greetd.enable = true;
  programs.dms-greeter = {
    enable = true;
    compositor.name = "niri";
  };

  # Controllers
  hardware.uinput.enable = true;
  hardware.xpadneo.enable = true;
  hardware.xone.enable = true;
  hardware.steam-hardware.enable = true;

  systemd.user.services.umbriel.environment = {
    WLR_RENDERER_ALLOW_SOFTWARE = "1";
  };

  fonts.packages = with pkgs; [
    monaspace
    atkinson-hyperlegible-next
    atkinson-hyperlegible-mono
    serenityos-emoji-font
    envypn-font
  ];

  programs.niri.enable = true;
  programs.dank-material-shell = {
    enable = true;
    systemd = {
      enable = false;             # Systemd service for auto-start
      restartIfChanged = true;   # Auto-restart dms.service when dms-shell changes
    };
    # Core features
    enableSystemMonitoring = true;     # System monitoring widgets
    enableVPN = true;                  # VPN management widget
    enableDynamicTheming = true;       # Wallpaper-based theming (matugen)
    enableAudioWavelength = true;      # Audio visualizer (cava)
    enableCalendarEvents = true;       # Calendar integration (khal)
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
      unstablePkgs.umbriel
      unstablePkgs.dux-files
      unstablePkgs.dux-search
      unstablePkgs.dux-calendar
      unstablePkgs.dux-gop
      unstablePkgs.matugen    # required for Dux Shell's dynamic wallpaper-based theming
      kdePackages.kdeconnect-kde
      kdePackages.dolphin
      kdePackages.partitionmanager
      gnome-disk-utility
      inputs.niri-shot.packages.x86_64-linux.default
    ];
    misc = with pkgs; [
      xwayland-satellite
      desktop-file-utils
      kdePackages.kdialog
      zenity
      evtest # Bongo Cat
      libinput # Bongo Cat
      wl-clipboard
      glib
      neowall
      libappindicator-gtk3 # Dux Shell
      bubblewrap # Required for Dux Files thumbnail sandboxing
      steam-run
      appimage-run
      jstest-gtk
    ];
  in lib.flatten [
    python
    ruby
    de
    misc
  ];
}
