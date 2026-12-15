{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ../../local-ai.nix
  ];

  # Endurecimiento de permisos en /boot (random-seed) sin modificar hardware-configuration.nix
  fileSystems."/boot".options = lib.mkForce [
    "fmask=0077"
    "dmask=0077"
  ];

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
    extraEntries = {
      "freebsd.conf" = ''
        title FreeBSD 15
        efi   /EFI/freebsd/loader.efi
        sort-key 2
      '';
    };
  };

  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # =========================================================================
  # HARDWARE Y GRÁFICOS (ThinkPad E14 Gen 6 AMD - Ryzen 5 7535HS / Radeon 660M)
  # =========================================================================
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Actualizaciones oficiales de BIOS/UEFI de Lenovo (fwupdmgr)
  services.fwupd.enable = true;

  networking.hostName = "thinkpad";
  # networking.wireless.enable = true; # Desactivado para evitar conflicto con NetworkManager
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Madrid";

  #services.getty.autologinUser = "thedrituss";

  programs.niri.enable = true;

  services.udev.packages = [ pkgs.swayosd ];

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_ES.UTF-8";
    LC_IDENTIFICATION = "es_ES.UTF-8";
    LC_MEASUREMENT = "es_ES.UTF-8";
    LC_MONETARY = "es_ES.UTF-8";
    LC_NAME = "es_ES.UTF-8";
    LC_NUMERIC = "es_ES.UTF-8";
    LC_PAPER = "es_ES.UTF-8";
    LC_TELEPHONE = "es_ES.UTF-8";
    LC_TIME = "es_ES.UTF-8";
  };

  services.xserver.xkb = {
    layout = "es";
    variant = "";
  };

  console.keyMap = "es";

  users.users."thedrituss" = {
    isNormalUser = true;
    description = "thedrituss";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "render"
      "input"
    ];
    packages = with pkgs; [ ];
  };

  nixpkgs.config.allowUnfree = true;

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

  environment.variables.EDITOR = "nvim";

  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    kitty
    direnv
    waybar
    git
    tree
    hyprpaper
    wofi
    swayosd
    firefox
    brave
    neovim
    rnote
    xournalpp
    krita
    nil
    unzip
    wl-clipboard
    grim
    slurp
    satty
    ripgrep
    fd
    fzf
    yazi
    nixd
    brightnessctl
    tree-sitter
    nodejs
    kdePackages.okular
    wireguard-tools
    pipewire
    qutebrowser
    tmux
    vis
    python315
    xwayland-satellite

    jetbrains.clion
    cmake
    gnumake
    gcc
    gdb
    ninja

    opentabletdriver

    easyeffects
  ];

  # ==============================
  # OPENTABLET
  hardware.opentabletdriver.enable = true;
  # ==============================

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
  ];

  security.rtkit.enable = true;

  # =========================================================================
  # OPTIMIZACIÓN DE BATERÍA Y RENDIMIENTO (TLP para ThinkPad E14 Gen 6 AMD)
  # =========================================================================
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 60;
      START_CHARGE_THRESH_BAT0 = 40;
      STOP_CHARGE_THRESH_BAT0 = 80;

      # Perfiles ACPI de Lenovo (regulan TDP del Ryzen 5 7535HS y curva del ventilador)
      PLATFORM_PROFILE_ON_AC = "performance";
      PLATFORM_PROFILE_ON_BAT = "low-power";

      # --- FIX ETHERNET: Excluye solo el chip Realtek (r8169) sin penalizar GPU/NVMe ---
      PCIE_ASPM_ON_AC = "default";
      PCIE_ASPM_ON_BAT = "powersupersave";
      RUNTIME_PM_ON_AC = "on";
      RUNTIME_PM_ON_BAT = "auto";
      RUNTIME_PM_DRIVER_DENYLIST = "r8169";
    };
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Configuración de WireGuard
  networking.wg-quick.interfaces = {
    wg0 = {
      configFile = "/etc/wireguard/wg0.conf";
      autostart = false;
    };
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nix.settings = {
    auto-optimise-store = true;
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  system.stateVersion = "26.05";
}
