{ pkgs, ... }:

{
  imports = [
    ./shell.nix
    ./dotfiles.nix
  ];

  home.username = "thedrituss";
  home.homeDirectory = "/home/thedrituss";
  home.stateVersion = "26.05";

  # =========================================================================
  # TEMA DE CURSOR (Compatible con Wayland y X11/XWayland)
  # =========================================================================
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 10;
  };

  # Paquetes a nivel de usuario
  home.packages = with pkgs; [
    google-antigravity
    google-antigravity-ide
    google-antigravity-cli
  ];
}
