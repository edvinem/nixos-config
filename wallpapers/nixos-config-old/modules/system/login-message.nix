{ lib, config, pkgs, ... }:

with lib;

{
  options.system.loginMessage = {
    enable = mkEnableOption "Enable enhanced login message with security info";
    
    showSystemInfo = mkOption {
      type = types.bool;
      default = true;
      description = "Show system information (hostname, uptime, load)";
    };
    
    showSecurityStatus = mkOption {
      type = types.bool;
      default = true;
      description = "Show security status (fail2ban, firewall, updates)";
    };
    
    showLastLogins = mkOption {
      type = types.bool;
      default = true;
      description = "Show last 3 login attempts (successful and failed)";
    };
    
    showActiveUsers = mkOption {
      type = types.bool;
      default = true;
      description = "Show currently logged in users";
    };
    
    customBanner = mkOption {
      type = types.lines;
      default = "";
      description = "Custom banner text to show before system info";
    };
  };

  config = mkIf config.system.loginMessage.enable {
    
    # Disable default MOTD (use mkForce to override any existing settings)
    users.motd = mkForce "";  # Empty string, not null
    services.openssh.settings.PrintMotd = mkForce false;
    
    # Create dynamic MOTD script
    environment.etc."profile.d/login-message.sh" = {
      text = ''
        #!${pkgs.bash}/bin/bash
        # Enhanced Login Message Script
        
        # Colors
        RED='\033[0;31m'
        GREEN='\033[0;32m'
        YELLOW='\033[1;33m'
        BLUE='\033[0;34m'
        MAGENTA='\033[0;35m'
        CYAN='\033[0;36m'
        WHITE='\033[1;37m'
        GRAY='\033[0;90m'
        NC='\033[0m' # No Color
        
        # Get terminal width
        COLS=$(${pkgs.ncurses}/bin/tput cols 2>/dev/null || echo 80)
        ((COLS > 100)) && COLS=100
        
        echo ""
        
        # Custom banner if set
        ${optionalString (config.system.loginMessage.customBanner != "") ''
        echo -e "''${CYAN}"
        echo "${config.system.loginMessage.customBanner}"
        echo -e "''${NC}"
        echo ""
        ''}
        
        # Get hostname
        HOSTNAME=$(${pkgs.nettools}/bin/hostname || ${pkgs.coreutils}/bin/uname -n || echo "unknown")
        
        # Header
        HOSTNAME_UPPER=$(${pkgs.coreutils}/bin/echo "$HOSTNAME" | ${pkgs.coreutils}/bin/tr '[:lower:]' '[:upper:]')
        
        echo -e "''${WHITE}╔═══════════════════════════════════════════════════════════════════╗''${NC}"
        echo -e "''${WHITE}║            WELCOME TO $HOSTNAME_UPPER                              ║''${NC}"
        echo -e "''${WHITE}╚═══════════════════════════════════════════════════════════════════╝''${NC}"
        echo ""
        
        ${optionalString config.system.loginMessage.showSystemInfo ''
        # System Information
        echo -e "''${BLUE}╔═══ System Information ═══════════════════════════════════════════╗''${NC}"
        
        UPTIME=$(${pkgs.procps}/bin/uptime -p | ${pkgs.gnused}/bin/sed 's/up //')
        LOAD=$(${pkgs.procps}/bin/uptime | ${pkgs.gawk}/bin/awk -F'load average:' '{print $2}')
        LOAD=$(echo "$LOAD" | ${pkgs.gnused}/bin/sed 's/^[[:space:]]*//')  # Trim leading spaces
        KERNEL=$(${pkgs.coreutils}/bin/uname -r)
        PROCS=$(${pkgs.coreutils}/bin/nproc)
        MEM_TOTAL=$(${pkgs.procps}/bin/free -h | ${pkgs.gawk}/bin/awk '/^Mem:/ {print $2}')
        MEM_USED=$(${pkgs.procps}/bin/free -h | ${pkgs.gawk}/bin/awk '/^Mem:/ {print $3}')
        MEM_PERCENT=$(${pkgs.procps}/bin/free | ${pkgs.gawk}/bin/awk '/^Mem:/ {printf "%.0f", $3/$2 * 100}')
        DISK_ROOT=$(${pkgs.coreutils}/bin/df -h / | ${pkgs.gawk}/bin/awk 'NR==2 {print $5}')
        
        printf "  ''${CYAN}Hostname:''${NC}      %s\n" "$HOSTNAME"
        printf "  ''${CYAN}Uptime:''${NC}        %s\n" "$UPTIME"
        printf "  ''${CYAN}Load Average:''${NC}  %s\n" "$LOAD"
        printf "  ''${CYAN}Kernel:''${NC}        %s\n" "$KERNEL"
        printf "  ''${CYAN}CPU Cores:''${NC}     %s\n" "$PROCS"
        printf "  ''${CYAN}Memory:''${NC}        %s / %s (%s%% used)\n" "$MEM_USED" "$MEM_TOTAL" "$MEM_PERCENT"
        printf "  ''${CYAN}Disk (root):''${NC}   %s used\n" "$DISK_ROOT"
        
        echo -e "''${BLUE}╚══════════════════════════════════════════════════════════════════╝''${NC}"
        echo ""
        ''}
        
        ${optionalString config.system.loginMessage.showLastLogins ''
        # Last Login Information (PREVIOUS logins, not current!)
        echo -e "''${YELLOW}╔═══ Login History ════════════════════════════════════════════════╗''${NC}"
        
        # Get PREVIOUS successful logins (exclude current session)
        CURRENT_PTS=$(${pkgs.coreutils}/bin/tty | ${pkgs.gnused}/bin/sed 's/\/dev\///')
        LAST_LOGINS=$(${pkgs.util-linux}/bin/last -n 10 -w "$USER" | ${pkgs.gnugrep}/bin/grep -v "still logged in" | ${pkgs.gnugrep}/bin/grep -v "$CURRENT_PTS" | ${pkgs.coreutils}/bin/head -n 3)
        
        if [ -n "$LAST_LOGINS" ]; then
          echo -e "  ''${GREEN}Previous successful logins:''${NC}"
          echo "$LAST_LOGINS" | while IFS= read -r line; do
            printf "    ''${GRAY}%s''${NC}\n" "$line"
          done
        else
          echo -e "  ''${GREEN}No previous login history found''${NC}"
        fi
        
        echo ""
        
        # Failed login attempts since last successful login
        if [ -f /var/log/auth.log ]; then
          FAILED_LOGINS=$(${pkgs.sudo}/bin/sudo ${pkgs.gnugrep}/bin/grep "Failed password" /var/log/auth.log 2>/dev/null | ${pkgs.gnugrep}/bin/grep "$USER" | ${pkgs.coreutils}/bin/tail -n 5 | ${pkgs.coreutils}/bin/wc -l)
          if [ "$FAILED_LOGINS" -gt 0 ]; then
            echo -e "  ''${RED}⚠ WARNING: $FAILED_LOGINS failed login attempts detected!''${NC}"
            ${pkgs.sudo}/bin/sudo ${pkgs.gnugrep}/bin/grep "Failed password" /var/log/auth.log 2>/dev/null | ${pkgs.gnugrep}/bin/grep "$USER" | ${pkgs.coreutils}/bin/tail -n 3 | while IFS= read -r line; do
              TIMESTAMP=$(echo "$line" | ${pkgs.gawk}/bin/awk '{print $1, $2, $3}')
              IP=$(echo "$line" | ${pkgs.gnugrep}/bin/grep -oP 'from \K[0-9.]+')
              printf "    ''${RED}%s from %s''${NC}\n" "$TIMESTAMP" "$IP"
            done
            echo ""
          fi
        fi
        
        # Last login from different IP (security check)
        CURRENT_IP=$(echo $SSH_CONNECTION | ${pkgs.gawk}/bin/awk '{print $1}')
        if [ -n "$CURRENT_IP" ]; then
          PREV_IP=$(${pkgs.util-linux}/bin/last -n 20 -w "$USER" | ${pkgs.gnugrep}/bin/grep -v "$CURRENT_IP" | ${pkgs.gnugrep}/bin/grep -v "still logged in" | ${pkgs.coreutils}/bin/head -n 1 | ${pkgs.gawk}/bin/awk '{print $(NF-1)}')
          if [ -n "$PREV_IP" ] && [ "$PREV_IP" != "$CURRENT_IP" ]; then
            echo -e "  ''${YELLOW}ℹ Previous login from different IP: $PREV_IP''${NC}"
            echo ""
          fi
        fi
        
        echo -e "''${YELLOW}╚══════════════════════════════════════════════════════════════════╝''${NC}"
        echo ""
        ''}
        
        ${optionalString config.system.loginMessage.showActiveUsers ''
        # Currently logged in users
        ACTIVE_USERS=$(${pkgs.coreutils}/bin/who | ${pkgs.coreutils}/bin/wc -l)
        if [ "$ACTIVE_USERS" -gt 1 ]; then
          echo -e "''${MAGENTA}╔═══ Active Users ═════════════════════════════════════════════════╗''${NC}"
          echo -e "  ''${WHITE}$ACTIVE_USERS users currently logged in:''${NC}"
          ${pkgs.coreutils}/bin/who | while IFS= read -r line; do
            printf "    ''${GRAY}%s''${NC}\n" "$line"
          done
          echo -e "''${MAGENTA}╚══════════════════════════════════════════════════════════════════╝''${NC}"
          echo ""
        fi
        ''}
        
        ${optionalString config.system.loginMessage.showSecurityStatus ''
        # Security Status
        echo -e "''${RED}╔═══ Security Status ══════════════════════════════════════════════╗''${NC}"
        
        # Fail2ban status
        if ${pkgs.systemd}/bin/systemctl is-active --quiet fail2ban 2>/dev/null; then
          BANNED=$(${pkgs.sudo}/bin/sudo ${pkgs.fail2ban}/bin/fail2ban-client status sshd 2>/dev/null | ${pkgs.gnugrep}/bin/grep "Currently banned" | ${pkgs.gawk}/bin/awk '{print $NF}' || echo "0")
          if [ "$BANNED" -gt 0 ]; then
            printf "  ''${RED}Fail2ban: Active (%s IPs banned)''${NC}\n" "$BANNED"
          else
            printf "  ''${GREEN}Fail2ban: Active (0 IPs banned)''${NC}\n"
          fi
        else
          printf "  ''${YELLOW}Fail2ban: Inactive''${NC}\n"
        fi
        
        # Firewall status
        if ${pkgs.systemd}/bin/systemctl is-active --quiet nftables 2>/dev/null; then
          printf "  ''${GREEN}Firewall: Active (nftables)''${NC}\n"
        elif ${pkgs.systemd}/bin/systemctl is-active --quiet iptables 2>/dev/null; then
          printf "  ''${GREEN}Firewall: Active (iptables)''${NC}\n"
        else
          printf "  ''${RED}Firewall: Inactive''${NC}\n"
        fi
        
        # SSH configuration check
        if ${pkgs.gnugrep}/bin/grep -q "^PasswordAuthentication no" /etc/ssh/sshd_config 2>/dev/null; then
          printf "  ''${GREEN}SSH: Password auth disabled ✓''${NC}\n"
        else
          printf "  ''${YELLOW}SSH: Password auth enabled''${NC}\n"
        fi
        
        # System updates available (NixOS)
        if [ -x /run/current-system/sw/bin/nixos-version ]; then
          CURRENT_GEN=$(/run/current-system/sw/bin/nixos-version | ${pkgs.gawk}/bin/awk '{print $2}' | ${pkgs.coreutils}/bin/tr -d '()')
          printf "  ''${CYAN}NixOS: Generation %s''${NC}\n" "$CURRENT_GEN"
        elif [ -f /etc/os-release ]; then
          VERSION=$(${pkgs.gnugrep}/bin/grep VERSION_ID /etc/os-release | ${pkgs.coreutils}/bin/cut -d'"' -f2)
          printf "  ''${CYAN}NixOS: %s''${NC}\n" "$VERSION"
        fi
        
        echo -e "''${RED}╚══════════════════════════════════════════════════════════════════╝''${NC}"
        echo ""
        ''}
        
        # Footer with tips
        echo -e "''${GRAY}═══════════════════════════════════════════════════════════════════''${NC}"
        echo -e "  ''${WHITE}Quick Commands:''${NC}"
        echo -e "    ''${CYAN}last''${NC}           - View login history"
        echo -e "    ''${CYAN}journalctl -u sshd -f''${NC} - Monitor SSH logs"
        echo -e "    ''${CYAN}sudo fail2ban-client status sshd''${NC} - Check banned IPs"
        echo -e "''${GRAY}═══════════════════════════════════════════════════════════════════''${NC}"
        echo ""
      '';
      mode = "0755";
    };
    
    # Source the script in shell profiles
    programs.bash.interactiveShellInit = mkAfter ''
      # Show login message on interactive login shells only
      if [ -n "$PS1" ] && [ -z "$LOGIN_MESSAGE_SHOWN" ]; then
        export LOGIN_MESSAGE_SHOWN=1
        source /etc/profile.d/login-message.sh
      fi
    '';
    
    programs.zsh.interactiveShellInit = mkAfter ''
      # Show login message on interactive login shells only
      if [ -n "$PS1" ] && [ -z "$LOGIN_MESSAGE_SHOWN" ]; then
        export LOGIN_MESSAGE_SHOWN=1
        source /etc/profile.d/login-message.sh
      fi
    '';
    
    # Allow reading auth logs for failed login detection
    # Only add if the user exists
    security.sudo.extraRules = mkIf (hasAttr "nixuser" config.users.users) [
      {
        users = [ "nixuser" ];
        commands = [
          {
            command = "${pkgs.gnugrep}/bin/grep";
            options = [ "NOPASSWD" ];
          }
          {
            command = "${pkgs.fail2ban}/bin/fail2ban-client";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
    
    # Ensure required packages are available
    environment.systemPackages = with pkgs; [
      ncurses # for tput
      procps # for uptime, free
      util-linux # for last, who
      coreutils # for cut, tr, wc, head, tail, etc
      gnugrep
      gnused
      gawk
      systemd # for systemctl
    ];
  };
}