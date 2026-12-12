# Noctalia shell + Umbriel compositor desktop environment (NixOS side)
#
# Import this from a host to use the Noctalia + Umbriel stack:
#   inputs.self.nixosModules.noctalia-umbriel
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  imports = [
    inputs.umbriel.nixosModules.default
    inputs.noctalia.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
  ];

  # Compositor + shell
  programs.umbriel.enable = true;
  programs.noctalia = {
    enable = true;
    # Noctalia is started by Umbriel (see general.autostart in the home-manager
    # config), so the systemd user service is not used.
    systemd.enable = false;
    # NetworkManager, Bluetooth, UPower and a power profile daemon.
    recommendedServices.enable = true;
  };

  # Login screen
  services.displayManager.noctalia-greeter = {
    enable = true;
    # Let the desktop user push the current Noctalia appearance to the greeter
    # without an interactive Polkit prompt.
    passwordless-sync-users = [ "oz" ];
    settings = {
      # Umbriel registers its session through services.displayManager.sessionPackages.
      session.default = "umbriel";
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
        path = pkgs.bibata-cursors;
      };
    };
  };

  # Luciole file manager: register its FileChooser portal backend. The Umbriel
  # portal already prefers Luciole when it is installed, so no portals.conf
  # override is needed.
  xdg.portal.extraPortals = [
    inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Software rendering fallback for machines without a usable GPU (e.g. VMs)
  systemd.user.services.umbriel.environment = {
    WLR_RENDERER_ALLOW_SOFTWARE = "1";
  };
}
