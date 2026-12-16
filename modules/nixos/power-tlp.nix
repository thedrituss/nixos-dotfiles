{ ... }:

{
  # =========================================================================
  # GRÁFICOS Y FIRMWARE DE LENOVO
  # =========================================================================
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Actualizaciones oficiales de BIOS/UEFI de Lenovo (fwupdmgr)
  services.fwupd.enable = true;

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
}
