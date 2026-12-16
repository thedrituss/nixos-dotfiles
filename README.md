# NixOS Flake — ThinkPad E14 Gen 6 AMD (`thinkpad`)

Configuración modular de NixOS y Home Manager para un Lenovo ThinkPad E14 Gen 6 AMD (Ryzen 5 7535HS / Radeon 660M) con compositor **Niri**, **Waybar**, **Neovim (LazyVim)** con LSPs/herramientas nativas de NixOS y stack de **IA local** (`llama-swap` + `aichat`).

## Estructura del repositorio

```text
/etc/nixos
├── flake.nix                   # Entradas fijadas (sin modificar flake.lock), formatter nixfmt y salida thinkpad
├── flake.lock                  # Versiones bloqueadas de nixpkgs, home-manager, antigravity-nix y spicetify-nix
├── hosts/
│   └── thinkpad/
│       ├── default.nix         # Punto de entrada del host (importa hardware, host config y módulos NixOS)
│       ├── configuration.nix   # Arranque systemd-boot (+ entrada FreeBSD), locale, usuario y ajustes Nix
│       └── hardware-configuration.nix  # Escaneo autogenerado intacto
├── modules/
│   ├── nixos/
│   │   ├── desktop-niri.nix    # Niri, Soteria Polkit, mako, swaylock/swayidle, PipeWire, fuentes y utilidades Wayland
│   │   ├── power-tlp.nix       # Gráficos Vulkan/OpenGL (hardware.graphics), fwupd y perfil TLP ThinkPad AMD
│   │   ├── networking.nix      # NetworkManager y WireGuard (wg-quick wg0)
│   │   ├── local-ai.nix        # TTM/GTT 24 GiB, zramSwap, drirc RADV unified heap y servicio llama-swap
│   │   └── apps-dev.nix        # Spicetify, Steam, nh, apps de escritorio y toolchain/LSPs nativos para Neovim
│   └── home/
│       ├── default.nix         # Usuario Home Manager, cursor Bibata (tamaño 10) y paquetes de usuario
│       ├── shell.nix           # EDITOR=nvim, Bash + aliases (niri, aisys/aithink/aideep), direnv y SSH
│       └── dotfiles.nix        # Enlaces a config/{niri,waybar,vis} y mkOutOfStoreSymlink a config/nvim
└── config/
    ├── niri/config.kdl         # Configuración de Niri 26.04 (atajos, monitores, swayidle/swaylock, cursor 10)
    ├── waybar/{config.jsonc,style.css}  # Barra nativa niri/workspaces, niri/window, k10temp, pulseaudio y red
    ├── nvim/                   # LazyVim con Mason deshabilitado y servidores LSP/linters/formateadores desde Nix
    └── vis/                    # Configuración de visor vis (internalizada en el repositorio)
```

## Sesión Niri y escritorio

- **Compositor y notificaciones**: `programs.niri.enable = true` (con soporte XWayland integrado en Niri 26.04) y `mako`.
- **Polkit y bloqueo**: `security.soteria.enable = true` (servicio systemd de usuario) junto con `swaylock`, `swayidle` y `security.pam.services.swaylock = {}`.
  - Inactividad automática en `config/niri/config.kdl`: bloqueo a los 5 min (`300s`), apagado de pantallas a los 10 min (`600s`) y bloqueo antes de suspender (`before-sleep`).
  - Atajo manual de bloqueo: `Mod+Alt+L`.
  - Movimiento vertical de ventanas: `Mod+Shift+Up` / `Mod+Shift+Down`.
- **Waybar 0.16.0**: módulos `niri/workspaces` y `niri/window`, sensor térmico `k10temp` (`temp1_input`), `pavucontrol` al pulsar en audio y `kitty -e nmtui` al pulsar en red.
- **Neovim**: enlazado fuera del store (`mkOutOfStoreSymlink "/etc/nixos/config/nvim"`) para permitir actualizaciones de `lazy-lock.json`, con `mason.nvim` y `mason-lspconfig.nvim` deshabilitados y `nixd` como único LSP de Nix.

## IA local (`modules/nixos/local-ai.nix`)

- **TTM/GTT**: reserva de 24 GiB (`ttm.pages_limit=6291456`, `ttm.page_pool_size=6291456`) con `amdgpu` en `initrd`, `zramSwap` (25 %) y `vm.vfs_cache_pressure = 50`.
- **RADV**: `environment.etc."drirc"` habilita `radv_enable_unified_heap_on_apu` para `llama-server`, `llama-cli`, `llama-bench` y `llama-fit-params`.
- **Servicio `llama-swap`**: escucha en `127.0.0.1:8080` bajo demanda (`globalTTL = 600`), endurecido con systemd (`DynamicUser`, `ProtectSystem=strict`, acceso restringido a `char-drm`).
- **Aliases de usuario**: `aisys`, `aithink`, `aideep`, `ai-ps` y `ai-logs`.

## Flujo de trabajo con Flakes

### Verificación sin root / offline

```bash
nix fmt /etc/nixos
nix flake check --no-build --offline /etc/nixos
nix eval --offline --json /etc/nixos#nixosConfigurations.thinkpad.config.warnings
nix eval --offline --json /etc/nixos#nixosConfigurations.thinkpad.config.home-manager.users.thedrituss.warnings
niri validate -c /etc/nixos/config/niri/config.kdl
```

### Prueba temporal y despliegue

```bash
# Probar la configuración sin añadir entrada de arranque permanente:
sudo nixos-rebuild test --flake /etc/nixos#thinkpad

# Aplicar y hacer permanente (o usando nh):
sudo nixos-rebuild switch --flake /etc/nixos#thinkpad
nh os switch /etc/nixos -H thinkpad
```
