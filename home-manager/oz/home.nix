# This is your home-manager configuration file
# Use this to configure your home environment (it replaces ~/.config/nixpkgs/home.nix)
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  # You can import other home-manager modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/home-manager):
    # inputs.self.homeManagerModules.example

    # Or modules exported from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModules.default

    # You can also split up your configuration and import pieces of it here:
    # ./nvim.nix
    ../desktop.nix
    inputs.nix-flatpak.homeManagerModules.nix-flatpak

    # Desktop environment (swap for inputs.self.homeManagerModules.dux-niri)
    inputs.self.homeManagerModules.noctalia-umbriel
  ];
  fonts.fontconfig = {
    defaultFonts = {
      serif = [ "Atkinson Hyperlegible Next" ];
      sansSerif = [ "Atkinson Hyperlegible Next" ];
      monospace = [ "Monaspace Xenon" ];
    };
  };

  # Add stuff for your user as you see fit:
  # programs.neovim.enable = true;
  #
  services.udiskie = {
    enable = true;
    automount = false;   # Automatically mount newly plugged-in drives
    notify = true;      # Show desktop notifications on mount/unmount
    tray = "auto";      # Show a system tray icon if a tray is available
  };
  services.syncthing = {
    enable = true;
  };
  programs.ghostty = {
    enable = true;
    settings = {
      font-family = "Monaspace Xenon";
    };
  };
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      # Web
      "x-scheme-handler/http"   = [ "zen.desktop" ];
      "x-scheme-handler/https"  = [ "zen.desktop" ];
      "x-scheme-handler/about"  = [ "zen.desktop" ];
      "x-scheme-handler/ftp"    = [ "zen.desktop" ];
      "text/html"               = [ "zen.desktop" ];
      "x-scheme-handler/chrome" = [ "zen.desktop" ];

      # Email
      "x-scheme-handler/mailto"       = [ "mozilla-thunderbird.desktop" ];  # add if you install thunderbird

      # GitHub
      "x-scheme-handler/x-github-client"           = [ "github-desktop.desktop" ];
      "x-scheme-handler/x-github-desktop-dev-auth" = [ "github-desktop.desktop" ];

      # Documents / office
      "application/pdf"                                                           = [ "zen.desktop" ];
      "application/vnd.oasis.opendocument.text"                                   = [ "onlyoffice-desktopeditors.desktop" ];
      "application/vnd.ms-word"                                                   = [ "onlyoffice-desktopeditors.desktop" ];
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"   = [ "onlyoffice-desktopeditors.desktop" ];
      "application/vnd.ms-excel"                                                  = [ "onlyoffice-desktopeditors.desktop" ];
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"         = [ "onlyoffice-desktopeditors.desktop" ];
      "application/vnd.ms-powerpoint"                                             = [ "onlyoffice-desktopeditors.desktop" ];
      "application/vnd.openxmlformats-officedocument.presentationml.presentation" = [ "onlyoffice-desktopeditors.desktop" ];

      # Images
      "image/svg+xml"                 = [ "inkscape.desktop" ];
      "image/*"                       = [ "gwenview.desktop" ];

      # Audio
      "audio/*"                       = [ "mpv.desktop" ];

      # Video
      "video/*"                       = [ "mpv.desktop" ];

      # Notes
      "x-scheme-handler/markdown"     = [ "obsidian.desktop" ];
      "text/x-markdown"               = [ "obsidian.desktop" ];

      # Text / code
      "text/x-python"                 = [ "zed.desktop" ];
      "text/x-rust"                   = [ "zed.desktop" ];
      "text/x-c++src"                 = [ "zed.desktop" ];
      "text/x-nix"                    = [ "zed.desktop" ];
      "text/x-nix-cache-info"         = [ "zed.desktop" ];
      "text/x-nix-narinfo"            = [ "zed.desktop" ];
      "text/x-nix-nar"                = [ "zed.desktop" ];
      "text/x-typst"                  = [ "vscodium.desktop" ];
      "text/*"                        = [ "zed.desktop" ];

      # Files
      "inode/directory"               = [ "dev.noctalia.luciole.desktop" ];

      # Archives
      "application/zip"               = [ "dev.noctalia.luciole.desktop" ];
      "application/gzip"              = [ "dev.noctalia.luciole.desktop" ];
      "application/vnd.tar"           = [ "dev.noctalia.luciole.desktop" ];
      "application/*"                 = [ "dev.noctalia.luciole.desktop" ];

      # Spotify / gaming schemes
      "x-scheme-handler/steam"        = [ "steam.desktop" ];
    };
  };
  services.flatpak = {
    enable = true;
    packages = [
      { appId = "ai.storyteller.artcraft-launcher"; origin = "artcraft-oci"; }
      { appId = "app.sharefi.Sharefi"; origin = "flathub"; }
    ];
    remotes = [
      { name = "flathub"; location = "https://dl.flathub.org/repo/flathub.flatpakrepo"; }
      { name = "artcraft-oci"; location = "https://getartcraft.com/artcraft-oci.flatpakrepo"; }
    ];
    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
  };

  home.packages = let
    desktopEnvironment = with pkgs; [
      opentabletdriver
      posy-cursors
    ];
    devTools = with pkgs; [
      gimp
      inkscape
      krita
      vscodium
      unityhub
      godot
      llama-cpp
      python3
      arduino-ide
      wireshark
      obsidian
      waydroid
      github-desktop
      zed-editor
    ];
    systemUtils = with pkgs; [
      bottles
      lutris
      protontricks
      protonplus
      gamemode
      inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
      ghostty
      fastfetch
      keepassxc
      rustdesk
      syncthing
      syncthingtray
      filen-desktop
      localsend
    ];
    modManagers = with pkgs; [
      gale
      rimsort
    ];
    gameLaunchers = with pkgs; [
      steam
      heroic
      itch
    ];
    emulators = with pkgs; [
      rpcs3
      pcsx2
      melonds
      dolphin-emu
      mgba
      ruffle
      azahar
    ];
    games = with pkgs; [
      prismlauncher
      osu-lazer-bin
    ];
    communication = with pkgs; [
      discord
      vesktop
      teams-for-linux
      thunderbird
    ];
    media = with pkgs; [
      obs-studio
      picard
      mpv
      kdePackages.gwenview
      onlyoffice-desktopeditors
      kdePackages.elisa
    ];
  in lib.flatten [
    desktopEnvironment
    devTools
    systemUtils
    modManagers
    gameLaunchers
    emulators
    games
    communication
    media
  ];

  # Enable home-manager and git
  programs.home-manager.enable = true;
  programs.git.enable = true;
  programs.git.lfs.enable = true;
  programs.gh.gitCredentialHelper.enable = true;


  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "26.05";
}
