# /etc/nixos/local-ai.nix
{ config, lib, pkgs, ... }:

let
  llamaCppPkg = pkgs.llama-cpp-vulkan;
  llamaServerBin = lib.getExe' llamaCppPkg "llama-server";
  modelsDir = "/var/lib/llama-models";

  vulkanBase = ''
    ${llamaServerBin} \
      --host 127.0.0.1 \
      --port ''${PORT} \
      --device Vulkan0 \
      --n-gpu-layers all \
      --flash-attn on \
      --load-mode none \
      --jinja \
      --parallel 1 \
      --kv-unified \
      --cache-ram 2048 \
      --poll 0 \
      --batch-size 2048 \
      --ubatch-size 512 \
      --threads 6
  '';
in
{
  # 1. Kernel TTM/GTT (24 GiB exactos = 24576 MiB / 6291456 páginas de 4 KiB)
  boot.kernelParams = [
    "ttm.pages_limit=6291456"
    "ttm.page_pool_size=6291456"
  ];
  hardware.amdgpu.initrd.enable = true;

  # 2. Optimización de memoria del sistema (tmpfs + zram)
  boot.tmp = {
    useTmpfs = true;
    tmpfsSize = "50%";
  };
  zramSwap = {
    enable = true;
    memoryPercent = 25;
  };
  boot.kernel.sysctl."vm.vfs_cache_pressure" = 50;

  # 3. Unificar heap Vulkan DEVICE_LOCAL en APU AMD para herramientas llama.cpp
  environment.etc."drirc".text = ''
    <driconf>
      <device driver="radv">
        <application name="llama-server" executable="llama-server">
          <option name="radv_enable_unified_heap_on_apu" value="true" />
        </application>
        <application name="llama-cli" executable="llama-cli">
          <option name="radv_enable_unified_heap_on_apu" value="true" />
        </application>
        <application name="llama-bench" executable="llama-bench">
          <option name="radv_enable_unified_heap_on_apu" value="true" />
        </application>
        <application name="llama-fit-params" executable="llama-fit-params">
          <option name="radv_enable_unified_heap_on_apu" value="true" />
        </application>
      </device>
    </driconf>
  '';

  # 4. Directorio persistente de modelos (solo lectura para el demonio)
  systemd.tmpfiles.rules = [
    "d ${modelsDir} 0755 root root -"
  ];

  # 5. Acceso a logs sin sudo y herramientas CLI
  users.users.thedrituss.extraGroups = [ "systemd-journal" ];
  environment.systemPackages = with pkgs; [
    aichat
    argc
    jq
    vulkan-tools
    amdgpu_top
    nvtopPackages.amd
  ];

  # 6. Orquestador bajo demanda en loopback (~0 MiB GTT en reposo)
  services.llama-swap = {
    enable = true;
    listenAddress = "127.0.0.1";
    port = 8080;
    openFirewall = false;
    settings = {
      healthCheckTimeout = 120;
      globalTTL = 600;
      logToStdout = "both";
      models = {
        # Principal diario: Sysadmin CLI + código rápido (KV F16 = ~0.69 GiB a 32K)
        "qwen3.6-fast" = {
          aliases = [ "daily" "sysadmin" "qwen3.6-35b-a3b" ];
          ttl = 600;
          cmd = ''
            ${vulkanBase} \
              --model ${modelsDir}/Qwen3.6-35B-A3B-UD-IQ4_NL_XL.gguf \
              --no-mmproj \
              --ctx-size 32768 \
              --cache-type-k f16 \
              --cache-type-v f16 \
              --reasoning off \
              --temp 0.6 \
              --top-p 0.85 \
              --top-k 20 \
              --min-p 0.01
          '';
        };

        # Mismo GGUF diario con razonamiento acotado (sin duplicar espacio en disco)
        "qwen3.6-think" = {
          ttl = 600;
          cmd = ''
            ${vulkanBase} \
              --model ${modelsDir}/Qwen3.6-35B-A3B-UD-IQ4_NL_XL.gguf \
              --no-mmproj \
              --ctx-size 32768 \
              --cache-type-k f16 \
              --cache-type-v f16 \
              --reasoning on \
              --reasoning-budget 4096 \
              --reasoning-budget-message "Resume and conclude now." \
              --no-reasoning-preserve \
              --temp 1.0 \
              --top-p 0.95 \
              --top-k 20 \
              --min-p 0.0
          '';
        };

        # Reserva de máximo razonamiento (depuración compleja Nix / C++ / systemd)
        "qwen3.8-deep" = {
          aliases = [ "deep" "debug" "qwen3.8-27b" ];
          ttl = 600;
          cmd = ''
            ${vulkanBase} \
              --model ${modelsDir}/Qwen3.8-27B-UD-Q4_K_XL.gguf \
              --no-mmproj \
              --ctx-size 32768 \
              --cache-type-k q8_0 \
              --cache-type-v q8_0 \
              --reasoning on \
              --reasoning-effort medium \
              --reasoning-budget 2048 \
              --reasoning-budget-message "Resume and conclude now." \
              --no-reasoning-preserve \
              --temp 1.0 \
              --top-p 0.95 \
              --top-k 20 \
              --min-p 0.0
          '';
        };
      };
    };
  };

  # 7. Endurecimiento systemd estricto y entorno Mesa RADV
  systemd.services.llama-swap = {
    environment = {
      AMD_VULKAN_ICD = "RADV";
      XDG_CACHE_HOME = "/var/cache/llama-swap";
      MESA_SHADER_CACHE_DIR = "/var/cache/llama-swap";
    };
    serviceConfig = {
      DynamicUser = lib.mkDefault true;
      SupplementaryGroups = [ "render" "video" ];
      CacheDirectory = lib.mkDefault "llama-swap";
      OOMScoreAdjust = 200;

      PrivateDevices = lib.mkForce false;
      DevicePolicy = lib.mkForce "closed";
      DeviceAllow = [ "char-drm rw" ];

      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      NoNewPrivileges = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;
      RestrictNamespaces = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      LockPersonality = true;
      CapabilityBoundingSet = "";
      AmbientCapabilities = "";
      UMask = "0077";

      RestrictAddressFamilies = lib.mkForce [ "AF_INET" "AF_INET6" "AF_UNIX" ];
      IPAddressDeny = "any";
      IPAddressAllow = "localhost";
      MemoryDenyWriteExecute = lib.mkForce false;
    };
  };
}
