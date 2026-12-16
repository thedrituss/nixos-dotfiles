{ config, ... }:

{
  # =========================================================================
  # DOTFILES / CONFIGURACIONES
  # =========================================================================
  home.file.".config/niri".source = ../../config/niri;
  home.file.".config/waybar".source = ../../config/waybar;
  home.file.".config/vis".source = ../../config/vis;

  # Enlace dinámico a Neovim (conserva escritura en lazy-lock.json)
  home.file.".config/nvim".source = config.lib.file.mkOutOfStoreSymlink "/etc/nixos/config/nvim";
}
