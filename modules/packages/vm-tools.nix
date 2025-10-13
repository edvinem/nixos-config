{ lib, config, pkgs, ... }:

with lib;

{
  options.packages.vm-tools = {
    enable = mkEnableOption "Enable VM guest tools and utilities";
    
    enableSpice = mkOption {
      type = types.bool;
      default = true;
      description = "Enable SPICE guest tools (for better graphics/clipboard)";
    };
    
    enableQemuAgent = mkOption {
      type = types.bool;
      default = true;
      description = "Enable QEMU guest agent (for host communication)";
    };
    
    enableVirtioDrivers = mkOption {
      type = types.bool;
      default = true;
      description = "Enable VirtIO drivers for better performance";
    };
  };

  config = mkIf config.packages.vm-tools.enable {
    
    # ============================================
    # QEMU Guest Agent
    # ============================================
    services.qemuGuest.enable = mkIf config.packages.vm-tools.enableQemuAgent true;
    
    # ============================================
    # SPICE Guest Tools
    # ============================================
    services.spice-vdagentd.enable = mkIf config.packages.vm-tools.enableSpice true;
    services.spice-webdavd.enable = mkIf config.packages.vm-tools.enableSpice true;
    
    # ============================================
    # VirtIO Drivers & Kernel Modules
    # ============================================
    boot.initrd.availableKernelModules = mkIf config.packages.vm-tools.enableVirtioDrivers [
      "virtio_pci"
      "virtio_scsi"
      "virtio_blk"
      "virtio_net"
      "virtio_balloon"
    ];
    
    boot.kernelModules = mkIf config.packages.vm-tools.enableVirtioDrivers [
      "virtio_pci"
      "virtio_balloon"
      "virtio_blk"
      "virtio_net"
      "virtio_ring"
      "virtio"
    ];
    
    # ============================================
    # VM-specific optimizations
    # ============================================
    boot.kernel.sysctl = {
      # Optimize for VM environment
      "vm.swappiness" = 10;
      "vm.vfs_cache_pressure" = 50;
    };
    
    # ============================================
    # VM Utilities
    # ============================================
    environment.systemPackages = with pkgs; [
      # Basic VM tools
      qemu-utils          # qemu-img, qemu-nbd, etc.
      
      # SPICE tools (if enabled)
    ] ++ optionals config.packages.vm-tools.enableSpice [
      spice-vdagent
      spice-gtk
    ];
  };
}