{ lib, config, pkgs, ... }:

with lib;

{
  options.packages.server-tools = {
    enable = mkEnableOption "Enable server development tools";
    
    enableVSCodeServer = mkOption {
      type = types.bool;
      default = true;
      description = "Enable VS Code Server for remote development (requires vscode-server module)";
    };
    
    vscodeServerEnableFHS = mkOption {
      type = types.bool;
      default = true;
      description = "Enable FHS environment for VS Code Server extensions";
    };
    
    enableDevelopmentTools = mkOption {
      type = types.bool;
      default = true;
      description = "Enable common development tools (git, gcc, make, etc.)";
    };
    
    enableLanguages = mkOption {
      type = types.listOf (types.enum [ "python" "nodejs" "rust" "go" "java" ]);
      default = [ "python" "nodejs" ];
      example = [ "python" "nodejs" "rust" "go" ];
      description = "Programming languages to install";
    };
    
    enableContainers = mkOption {
      type = types.bool;
      default = false;
      description = "Enable Docker/Podman container tools";
    };
  };

  config = mkIf config.packages.server-tools.enable {
    
    # ============================================
    # VS Code Server Configuration
    # ============================================
    # Note: Requires vscode-server module to be imported in system.nix
    services.vscode-server = mkIf config.packages.server-tools.enableVSCodeServer {
      enable = true;
      enableFHS = config.packages.server-tools.vscodeServerEnableFHS;
    };
    
    # ============================================
    # Development Tools
    # ============================================
    environment.systemPackages = with pkgs; 
      [
        htop
        btop
        iotop
        ncdu
        tree
        wget
        curl
        rsync
        tmux
        screen
        nettools
        dnsutils
        nmap
        tcpdump
        inetutils
        vim
        nano
        git
        gh
        sysstat
        iftop
        lsof
      ]
      
      ++ optionals config.packages.server-tools.enableDevelopmentTools [
        gcc
        gnumake
        cmake
        pkg-config
        binutils
        gdb
        valgrind
        strace
        ltrace
      ]
      
      ++ optionals (elem "python" config.packages.server-tools.enableLanguages) [
        python312
        python312Packages.pip
        python312Packages.virtualenv
        python312Packages.pipenv
      ]
      
      ++ optionals (elem "nodejs" config.packages.server-tools.enableLanguages) [
        nodejs_22
        nodePackages.npm
        nodePackages.yarn
        nodePackages.pnpm
      ]
      
      ++ optionals (elem "rust" config.packages.server-tools.enableLanguages) [
        rustc
        cargo
        rustfmt
        clippy
      ]
      
      ++ optionals (elem "go" config.packages.server-tools.enableLanguages) [
        go
        gopls
        gotools
      ]
      
      ++ optionals (elem "java" config.packages.server-tools.enableLanguages) [
        jdk21
        maven
        gradle
      ]
      
      ++ optionals config.packages.server-tools.enableContainers [
        docker-compose
        dive
        lazydocker
      ];
    
    programs.git = mkIf config.packages.server-tools.enableDevelopmentTools {
      enable = true;
      lfs.enable = true;
    };
    
    virtualisation.docker = mkIf config.packages.server-tools.enableContainers {
      enable = true;
      autoPrune.enable = true;
      autoPrune.dates = "weekly";
    };
    
    users.users = mkIf config.packages.server-tools.enableContainers {
      nixuser.extraGroups = [ "docker" ];
    };
    
  };
}