# Common Config for all hosts
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  console = {
    keyMap = "no"; # Or your desired console keymap (e.g., "no", "de", "fr")
  };
  services.flatpak.enable = true;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    ohMyZsh = {
      enable = true;
      theme = "agnoster"; # Velg favorittemaet ditt
      plugins = [
        "git"
        "sudo"
        "docker"
        "history"
      ];
    };

    # Aliases
    shellAliases = {
      ll = "ls -l";
      update = "sudo nixos-rebuild switch --flake"; # Append .#hostname after alias
    };
  };
  security.apparmor = {
    enable = true;
    enableCache = true;
    # Optional: custom policies or extra settings
    # policies = { ... };
  };
  # Limine Boot loader
  boot.loader = {
    # Explicitly disable other bootloaders
    systemd-boot.enable = false;
    grub.enable = false;

    # Enable Limine
    limine = {
      enable = true;
      efiSupport = true;
      secureBoot.enable = false; # Opt-in per host config
    };
    efi = {
      # Make sure UEFI variables can actually be written to EFI partition:
      canTouchEfiVariables = true;
    };
  };
  boot.initrd.kernelModules = [ "dm-crypt" "dm-mod" ];
  users.defaultUserShell = pkgs.zsh;

  environment.systemPackages = [
    pkgs.htop
    pkgs.fsearch # File Indexing
    pkgs.cliphist
    pkgs.wl-clip-persist
    pkgs.samba
  ];
}
