{ ... }:

{
  # networking.wireless.enable = true; # Desactivado para evitar conflicto con NetworkManager
  networking.networkmanager.enable = true;

  # Configuración de WireGuard
  networking.wg-quick.interfaces = {
    wg0 = {
      configFile = "/etc/wireguard/wg0.conf";
      autostart = false;
    };
  };
}
