{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./configuration.nix
    ../../modules/nixos/desktop-niri.nix
    ../../modules/nixos/power-tlp.nix
    ../../modules/nixos/networking.nix
    ../../modules/nixos/local-ai.nix
    ../../modules/nixos/apps-dev.nix
  ];
}
