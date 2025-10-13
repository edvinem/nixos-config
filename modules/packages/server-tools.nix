{ lib, config, pkgs, ... }:

with lib;

{
  options.packages.server-tools = {
    enable = mkEnableOption "Enable server development tools";
    
    enableVSCodeServer = mkOption {
      type = types.bool;
      default = true;
      description = "Enable VS Code Server for remote development";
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
    # VS Code Server
    # ============================================
    # Import the nixos-vscode-server module
    imports = mkIf config.packages.server-tools.enableVSCodeServer [
      (fetchTarball "https://github.com/nix-community/nixos-vscode-server/tarball/master")
    ];
    
    services.vscode-server = mkIf config.packages.server-tools.enableVSCodeServer {
      enable = true;
      enableFHS = config.packages.server-tools.vscodeServerEnableFHS;
    };
    
    # ============================================
    # Development Tools
    # ============================================
    environment.systemPackages = with pkgs; 
      # Base server tools (always installed)
      [
        # System utilities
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
        
        # Network tools
        nettools
        dnsutils
        nmap
        tcpdump
        inetutils
        
        # Text editors
        vim
        nano
        
        # Version control
        git
        gh              # GitHub CLI
        
        # System monitoring
        sysstat
        iftop
        lsof
      ]
      
      # Development tools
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
      
      # Python
      ++ optionals (elem "python" config.packages.server-tools.enableLanguages) [
        python312
        python312Packages.pip
        python312Packages.virtualenv
        python312Packages.pipenv
      ]
      
      # Node.js
      ++ optionals (elem "nodejs" config.packages.server-tools.enableLanguages) [
        nodejs_22
        nodePackages.npm
        nodePackages.yarn
        nodePackages.pnpm
      ]
      
      # Rust
      ++ optionals (elem "rust" config.packages.server-tools.enableLanguages) [
        rustc
        cargo
        rustfmt
        clippy
      ]
      
      # Go
      ++ optionals (elem "go" config.packages.server-tools.enableLanguages) [
        go
        gopls
        gotools
      ]
      
      # Java
      ++ optionals (elem "java" config.packages.server-tools.enableLanguages) [
        jdk21
        maven
        gradle
      ]
      
      # Container tools
      ++ optionals config.packages.server-tools.enableContainers [
        docker-compose
        dive            # Docker image explorer
        lazydocker      # Docker TUI
      ];
    
    # ============================================
    # Git Configuration
    # ============================================
    programs.git = mkIf config.packages.server-tools.enableDevelopmentTools {
      enable = true;
      lfs.enable = true;  # Git Large File Storage
    };
    
    # ============================================
    # Docker/Podman
    # ============================================
    virtualisation.docker = mkIf config.packages.server-tools.enableContainers {
      enable = true;
      autoPrune.enable = true;
      autoPrune.dates = "weekly";
    };
    
    # Add user to docker group
    users.users.nixuser.extraGroups = mkIf config.packages.server-tools.enableContainers [ "docker" ];
    
    # ============================================
    # Shell Improvements
    # ============================================
    programs.bash = {
      enableCompletion = true;
      shellAliases = {
        ll = "ls -la";
        ".." = "cd ..";
        "..." = "cd ../..";
        g = "git";
        gs = "git status";
        gp = "git pull";
        gc = "git commit";
        rebuild = "sudo nixos-rebuild switch";
      };
    };
    
  };
}