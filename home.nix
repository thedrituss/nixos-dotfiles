{ config, pkgs, ... }:

{
  home.username = "thedrituss";
  home.homeDirectory = "/home/thedrituss";
  home.stateVersion = "26.05";

  # =========================================================================
  # BASH (Login manual desde TTY)
  # =========================================================================
  home.sessionVariables = {
    EDITOR = "nvim";
  };

  programs.bash = {
    enable = true;
    shellAliases = {
      # Alias cómodo para iniciar Niri tecleando solo 'niri' tras el login
      niri = "niri-session";
      # Alias para stack de IA local (aichat + llama-swap)
      aisys = "aichat -r sysadmin-nixos";
      aithink = "aichat -m local:qwen3.6-think -r sysadmin-nixos";
      aideep = "aichat -m local:qwen3.8-deep -r sysadmin-nixos";
      ai-ps = "curl -s http://127.0.0.1:8080/running";
      ai-logs = "journalctl -u llama-swap -n 80 --no-pager";
    };
  };

  # =========================================================================
  # UTILIDADES Y HERRAMIENTAS
  # =========================================================================
  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    nix-direnv.enable = true;
  };

  programs.ssh = {
    enable = true;
    settings = {
      "oracle" = {
        HostName = "79.72.51.211";
        User = "opc";
        IdentityFile = "~/.ssh/oracle.key";
        ServerAliveInterval = "60";
      };
    };
  };

  # =========================================================================
  # DOTFILES / CONFIGURACIONES
  # =========================================================================
  # Sustituido Hyprland por Niri (apunta a la carpeta config/niri de tu repo)
  home.file.".config/niri".source = ./config/niri;
  home.file.".config/waybar".source = ./config/waybar;

  # Enlace dinámico a Neovim
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "/etc/nixos/config/nvim";

  home.file.".config/vis".source =
    config.lib.file.mkOutOfStoreSymlink "/home/thedrituss/nixos-files/config/vis";
  # =========================================================================
  # TEMA DE CURSOR (Compatible con Wayland y X11/XWayland)
  # =========================================================================
  home.pointerCursor = {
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
