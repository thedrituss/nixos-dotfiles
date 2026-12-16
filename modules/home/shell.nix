{ ... }:

{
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
      #niri = "niri-session";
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
    enableDefaultConfig = false;
    settings = {
      "*" = {
        ForwardAgent = false;
        AddKeysToAgent = "no";
        Compression = false;
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
        ControlMaster = "no";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "no";
      };
      "oracle" = {
        HostName = "79.72.51.211";
        User = "opc";
        IdentityFile = "~/.ssh/oracle.key";
        ServerAliveInterval = 60;
      };
    };
  };
}
