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
    inputs.luciole.homeModules.default
  ];

  programs.noctalia = {
    enable = true;
    settings = {
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Noctalia";
        # Render the Noctalia palette into the configs of other toolkits so
        # GTK, Qt/KDE and Luciole stay visually consistent with the shell.
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [
            "gtk3"
            "gtk4"
            "qt"
            "kcolorscheme"
            "luciole"
            "umbriel"
          ];
        };
      };

      # Plugins are fetched from the built-in official and community git
      # sources and activated by their fully-qualified "<author>/<plugin>" id.
      plugins.enabled = [
        # Community
        "vn1k/icons"
        "liamwh/emoji-picker"
        "anddevel/home-drawer"
        "fisherman/mathsym"
        "knyrps/nix-search"
        "mindnbytes/nix-status"
        "dmopp/nixos-updates"
        "icefish/phone-connect"
        "dotnetrob/cat"
        "samuelskovbakke/calculator-plus"
        "raycursive/discord-voice"

        # Official
        "noctalia/bongocat"
        "noctalia/kaomoji"
        "noctalia/umbriel-companion"
        "barrulus/umbriel-shaders"
      ];
    };

    # Commands the plugins above expect on Noctalia's PATH. The module wraps
    # the shell with these instead of rebuilding it.
    extraPackages = with pkgs; [
      python3 # icons, discord-voice
      zenity # icons folder picker
      fzf # mathsym, nix-search
      wtype # mathsym optional paste
      nix-search-tv # nix-search
      xdg-utils # nix-search "Open ..." actions
      libqalculate # calculator-plus (qalc)
      evtest # bongocat keyboard reactivity

      # Optional plugin dependencies
      uwsm # home-drawer (uwsm-app)
      sshfs # phone-connect SFTP browsing
      tack # nixos-updates tack pins
    ];
  };

  programs.umbriel = {
    enable = true;
    settings = ../../../home-manager/oz/config/umbriel/config.toml;
  };

  # Luciole replaces Dolphin as the file manager.
  programs.luciole = {
    enable = true;
    settings = {
      browser = {
        view_mode = "grid";
        show_hidden = false;
        show_preview = true;
        directories_first = true;
      };
    };
  };

  # GTK: Noctalia's GTK templates select adw-gtk3/adw-gtk3-dark and import the
  # generated CSS. Install the theme and keep icons/cursors consistent.
  home.packages = with pkgs; [
    adw-gtk3
    adwaita-icon-theme
    gsettings-desktop-schemas
  ];

  gtk = {
    enable = true;
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    cursorTheme = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };
  };

  # Qt: use qt6ct and point it at the palette Noctalia writes through the
  # "qt" built-in template. KDE apps additionally follow the "kcolorscheme"
  # template, which merges the same palette into kdeglobals.
  qt = {
    enable = true;
    platformTheme = {
      name = "qt6ct";
      package = pkgs.qt6Packages.qt6ct;
    };
    qt6ctSettings = {
      Appearance = {
        color_scheme_path = "${config.xdg.configHome}/qt6ct/colors/noctalia.conf";
        style = "Fusion";
      };
    };
  };
}
