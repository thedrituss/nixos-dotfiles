{ pkgs, inputs, ... }:

{
  # =========================================================================
  # Configuración de Spotify con Spicetify + Adblock
  # =========================================================================
  programs.spicetify =
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      enable = true;
      enabledExtensions = with spicePkgs.extensions; [
        adblock # Bloqueador de anuncios integrado
      ];
    };

  programs.steam.enable = true;

  programs.nh = {
    enable = true;
    flake = "/etc/nixos";
    clean.enable = false;
  };

  environment.systemPackages = with pkgs; [
    # Utilidades base y navegación
    vim
    wget
    curl
    git
    tree
    unzip
    ripgrep
    fd
    fzf
    yazi
    tmux
    vis
    firefox
    brave
    qutebrowser

    # Productividad, dibujo y documentos
    rnote
    xournalpp
    krita
    kdePackages.okular

    # Desarrollo, compilación y Neovim + LSPs/linters/formateadores nativos
    neovim
    tree-sitter
    nodejs
    python3
    jetbrains.clion
    cmake
    gnumake
    gcc
    gdb
    ninja

    nixd
    nixfmt
    statix
    clang-tools
    ruff
    pyright
    lua-language-server
    stylua
    shfmt
    marksman
    markdownlint-cli2
    prettier
    neocmakelsp
    cmake-format
    cmake-lint
  ];
}
