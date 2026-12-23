# modules/vfio-gaming.nix
{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.services.vfio-gaming;
  
  # GPU vendor-specifika inställningar
  vendorConfig = {
    nvidia = {
      kernelParams = [ "intel_iommu=on" ];
      blacklist = [ "nouveau" "nvidia" ];
      iommuType = "intel";
    };
    amd = {
      kernelParams = [ "amd_iommu=on" ];
      blacklist = [ "amdgpu" "radeon" ];
      iommuType = "amd";
    };
  };
  
  vendor = vendorConfig.${cfg.gpu.vendor};
  
in {
  options.services.vfio-gaming = {
    enable = mkEnableOption "VFIO GPU passthrough gaming setup";
    
    gpu = {
      vendor = mkOption {
        type = types.enum [ "nvidia" "amd" ];
        description = "GPU vendor";
        example = "nvidia";
      };
      
      pciIDs = mkOption {
        type = types.listOf types.str;
        description = "PCI IDs för GPU + audio (använd lspci -nn)";
        example = [ "10de:2482" "10de:228b" ];
      };
    };
    
    lookingGlass = {
      enable = mkEnableOption "Looking Glass shared memory";
      
      size = mkOption {
        type = types.int;
        default = 32;
        description = "Shared memory storlek i MB (32 för 1080p, 64 för 1440p, 128 för 4K)";
      };
    };
    
    cpu = {
      enablePinning = mkEnableOption "CPU pinning för bättre prestanda";
      
      hostCores = mkOption {
        type = types.listOf types.int;
        default = [ 0 1 ];
        description = "CPU cores reserverade för host";
      };
    };
    
    memory = {
      enableHugepages = mkEnableOption "1GB hugepages för bättre VM-prestanda";
      
      hugepagesCount = mkOption {
        type = types.int;
        default = 16;
        description = "Antal 1GB hugepages att reservera";
      };
    };
    
    user = mkOption {
      type = types.str;
      description = "Användarnamn för libvirtd/kvm-grupp";
    };
  };
  
  config = mkIf cfg.enable {
    
    # === KERNEL OCH BOOT KONFIGURATION ===
    boot = {
      # Kernel moduler
      kernelModules = [ 
        "kvm-${vendor.iommuType}"
        "vfio_virqfd" 
        "vfio_pci" 
        "vfio_iommu_type1" 
        "vfio"
      ] ++ optional cfg.lookingGlass.enable "kvmfr";
      
      # Kernel parametrar
      kernelParams = vendor.kernelParams ++ [
        "vfio-pci.ids=${concatStringsSep "," cfg.gpu.pciIDs}"
        "pcie_aspm=off"  # Förhindra PCIe power management problem
      ] ++ optionals cfg.memory.enableHugepages [
        "default_hugepagesz=1G"
        "hugepagesz=1G"
        "hugepages=${toString cfg.memory.hugepagesCount}"
      ];
      
      # Ladda VFIO tidigt i initrd (KRITISKT!)
      initrd.kernelModules = [ 
        "vfio_pci" 
        "vfio" 
        "vfio_iommu_type1" 
        "vfio_virqfd" 
      ];
      
      # Svartlista GPU-drivrutiner
      blacklistedKernelModules = vendor.blacklist;
      
      # Looking Glass kernel modul
      extraModulePackages = mkIf cfg.lookingGlass.enable [ 
        config.boot.kernelPackages.kvmfr 
      ];
      
      extraModprobeConfig = mkIf cfg.lookingGlass.enable ''
        options kvmfr static_size_mb=${toString cfg.lookingGlass.size}
      '';
    };
    
    # === VIRTUALISERING ===
    virtualisation.libvirtd = {
      enable = true;
      
      qemu = {
        package = pkgs.qemu_kvm;
        
        # OVMF för UEFI (krävs för Windows 11)
        ovmf = {
          enable = true;
          packages = [(pkgs.OVMF.override {
            secureBoot = true;
            tpmSupport = true;
          }).fd];
        };
        
        # TPM-emulering för Windows 11
        swtpm.enable = true;
        
        # Hugepages support
        verbatimConfig = mkIf cfg.memory.enableHugepages ''
          hugetlbfs_mount = "/dev/hugepages"
        '' + mkIf cfg.lookingGlass.enable ''
          cgroup_device_acl = [
            "/dev/null", "/dev/full", "/dev/zero",
            "/dev/random", "/dev/urandom",
            "/dev/ptmx", "/dev/kvm",
            "/dev/kvmfr0"
          ]
        '';
      };
    };
    
    # === LOOKING GLASS KONFIGURATION ===
    services.udev.extraRules = mkIf cfg.lookingGlass.enable ''
      SUBSYSTEM=="kvmfr", OWNER="${cfg.user}", GROUP="kvm", MODE="0660"
    '';
    
    # === ANVÄNDARRÄTTIGHETER ===
    users.users.${cfg.user}.extraGroups = [ "libvirtd" "kvm" ];
    
    # === PAKET ===
    environment.systemPackages = with pkgs; [
      virt-manager
      qemu_kvm
    ] ++ optional cfg.lookingGlass.enable looking-glass-client;
    
    # === NÄTVERK (Bridge för bättre prestanda) ===
    programs.virt-manager.enable = true;
    
    # === TIPS I SYSTEMET ===
    system.activationScripts.vfio-info = mkIf cfg.enable ''
      echo "=== VFIO Gaming Setup ==="
      echo "GPU Vendor: ${cfg.gpu.vendor}"
      echo "PCI IDs: ${concatStringsSep ", " cfg.gpu.pciIDs}"
      echo ""
      echo "Kontrollera VFIO binding:"
      echo "  lspci -nnk | grep -A3 ${head cfg.gpu.pciIDs}"
      echo ""
      ${optionalString cfg.lookingGlass.enable ''
        echo "Looking Glass: Enabled (${toString cfg.lookingGlass.size}MB)"
        echo "  Kör: looking-glass-client -f /dev/kvmfr0"
        echo ""
      ''}
      echo "Kör 'virt-manager' för att hantera VMs"
    '';
  };
}