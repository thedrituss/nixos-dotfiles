{
  lib,
  pkgs,
  ...
}:

{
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
  # HARDWARE Y FIRMWARE (ThinkPad E14 Gen 6 AMD - Ryzen 5 7535HS / Radeon 660M)
  # =========================================================================
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  networking.hostName = "thinkpad";

  time.timeZone = "Europe/Madrid";

  #services.getty.autologinUser = "thedrituss";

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
