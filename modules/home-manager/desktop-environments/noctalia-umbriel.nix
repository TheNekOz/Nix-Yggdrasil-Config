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
    };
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
