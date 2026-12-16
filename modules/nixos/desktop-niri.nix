{ pkgs, ... }:

{
  programs.niri.enable = true;

  # Agente Polkit nativo para Wayland (systemd user service)
  security.soteria.enable = true;

  # PAM para desbloqueo de swaylock
  security.pam.services.swaylock = { };

  environment.systemPackages = with pkgs; [
    mako
    swaylock
    swayidle
    pavucontrol
    kitty
    waybar
    wofi
    wl-clipboard
    grim
    slurp
    satty
    brightnessctl
    xwayland-satellite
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

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
}
