# Add your reusable home-manager modules to this directory, on their own file (https://nixos.wiki/wiki/Module).
# These should be stuff you would like to share with others, not your personal configurations.
{
  # Desktop environments
  dux-niri = import ./desktop-environments/dux-niri.nix;
  noctalia-umbriel = import ./desktop-environments/noctalia-umbriel.nix;

  # List your module files here
  # my-module = import ./my-module.nix;
}
