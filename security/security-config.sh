#!/bin/bash

# ArchM Security Configuration Script

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

# Security configuration
configure_security() {
    log "Configuring security settings..."
    
    # Enable AppArmor
    configure_apparmor
    
    # Configure firewall
    configure_firewall
    
    # Setup encryption
    configure_encryption
    
    # Harden system
    harden_system
    
    # Configure user permissions
    configure_permissions
    
    log "Security configuration completed"
}

# AppArmor configuration
configure_apparmor() {
    log "Configuring AppArmor..."
    
    # Install AppArmor if not present
    if ! command -v aa-status &> /dev/null; then
        pacman -S apparmor apparmor-profiles --noconfirm
    fi
    
    # Enable AppArmor
    systemctl enable apparmor
    systemctl start apparmor
    
    # Load default profiles
    aa-enforce /etc/apparmor.d/*
    
    # Create mobile-specific profiles
    create_apparmor_profiles
    
    log "AppArmor configured"
}

# Create AppArmor profiles for mobile apps
create_apparmor_profiles() {
    log "Creating mobile app profiles..."
    
    # Calls app profile
    cat > /etc/apparmor.d/usr.bin.calls << 'EOF'
# AppArmor profile for Calls application
#include <tunables/global>

/usr/bin/calls {
  #include <abstractions/base>
  #include <abstractions/dbus>
  #include <abstractions/nameservice>
  #include <abstractions/telephony>
  
  # Network access
  network inet stream,
  network inet6 stream,
  
  # Modem access
  /dev/ttyUSB* rw,
  /dev/cdc-wdm* rw,
  
  # Audio access
  /dev/snd/* rw,
  owner /run/user/*/pulse/* rw,
  
  # D-Bus access
  dbus send bus=session path="/org/freedesktop/Telepathy",
  dbus receive bus=session path="/org/freedesktop/Telepathy",
  
  # File access
  owner /home/** rw,
  owner /tmp/** rw,
  owner /var/tmp/** rw,
  
  # Deny sensitive files
  deny /etc/shadow r,
  deny /etc/gshadow r,
  deny /etc/passwd r,
}
EOF
    
    # Chats app profile
    cat > /etc/apparmor.d/usr.bin.chats << 'EOF'
# AppArmor profile for Chats application
#include <tunables/global>

/usr/bin/chats {
  #include <abstractions/base>
  #include <abstractions/dbus>
  #include <abstractions/nameservice>
  #include <abstractions/telephony>
  
  # Network access
  network inet stream,
  network inet6 stream,
  
  # Modem access
  /dev/ttyUSB* rw,
  /dev/cdc-wdm* rw,
  
  # Storage access
  owner /home/** rw,
  owner /tmp/** rw,
  owner /var/tmp/** rw,
  
  # D-Bus access
  dbus send bus=session path="/org/freedesktop/Telepathy",
  dbus receive bus=session path="/org/freedesktop/Telepathy",
  
  # Deny sensitive files
  deny /etc/shadow r,
  deny /etc/gshadow r,
  deny /etc/passwd r,
}
EOF
    
    # Reload AppArmor profiles
    apparmor_parser -r /etc/apparmor.d/usr.bin.calls
    apparmor_parser -r /etc/apparmor.d/usr.bin.chats
    
    log "AppArmor profiles created"
}

# Firewall configuration
configure_firewall() {
    log "Configuring firewall..."
    
    # Install UFW if not present
    if ! command -v ufw &> /dev/null; then
        pacman -S ufw --noconfirm
    fi
    
    # Configure UFW rules
    ufw --force reset
    
    # Default policies
    ufw default deny incoming
    ufw default allow outgoing
    
    # Allow essential services
    ufw allow ssh
    ufw allow 80/tcp
    ufw allow 443/tcp
    
    # Allow mobile-specific services
    ufw allow 53/udp    # DNS
    ufw allow 67/udp    # DHCP
    ufw allow 68/udp    # DHCP client
    ufw allow 5353/udp  # mDNS
    
    # Enable firewall
    ufw --force enable
    systemctl enable ufw
    systemctl start ufw
    
    log "Firewall configured"
}

# Encryption configuration
configure_encryption() {
    log "Configuring encryption..."
    
    # Install encryption tools
    pacman -S cryptsetup ecryptfs-utils --noconfirm
    
    # Enable encrypted swap
    if [ ! -f /etc/crypttab ]; then
        cat > /etc/crypttab << 'EOF'
# <target name>	<source device>	<key file>	<options>
swap	/dev/urandom	/dev/urandom	swap,cipher=aes-cbc-essiv:sha256,size=256
EOF
    fi
    
    # Configure home directory encryption
    if ! getent passwd ecryptfs-test > /dev/null 2>&1; then
        warn "Consider enabling home directory encryption for sensitive data"
    fi
    
    log "Encryption configured"
}

# System hardening
harden_system() {
    log "Hardening system..."
    
    # Kernel parameters
    cat > /etc/sysctl.d/99-security.conf << 'EOF'
# Network security
net.ipv4.ip_forward = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.secure_redirects = 0
net.ipv4.conf.default.secure_redirects = 0
net.ipv4.conf.all.log_martians = 1
net.ipv4.conf.default.log_martians = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.icmp_ignore_bogus_error_responses = 1
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_max_syn_backlog = 2048
net.ipv4.tcp_synack_retries = 2
net.ipv4.tcp_syn_retries = 5

# File system security
fs.protected_regular = 1
fs.protected_fifos = 1
fs.suid_dumpable = 0

# Memory security
kernel.dmesg_restrict = 1
kernel.kptr_restrict = 2
kernel.perf_event_paranoid = 3
kernel.randomize_va_space = 2

# Core dumps
kernel.core_pattern = |/bin/false

# Exec shield
kernel.exec-shield = 2

# Yama security
kernel.yama.ptrace_scope = 1
EOF
    
    # Apply sysctl settings
    sysctl -p /etc/sysctl.d/99-security.conf
    
    # Configure login security
    cat > /etc/security/limits.conf << 'EOF'
# Security limits
* soft core 0
* hard core 0
* soft nproc 1024
* hard nproc 4096
* soft fsize unlimited
* hard fsize unlimited
* soft cpu unlimited
* hard cpu unlimited
* soft as unlimited
* hard as unlimited
* soft memlock unlimited
* hard memlock unlimited
EOF
    
    # Configure password policy
    cat > /etc/security/pwquality.conf << 'EOF'
# Password quality requirements
minlen = 12
minclass = 3
maxrepeat = 3
maxclassrepeat = 3
dcredit = -1
ucredit = -1
lcredit = -1
ocredit = -1
dictcheck = 1
usercheck = 1
enforcing = 1
EOF
    
    log "System hardening completed"
}

# User permissions
configure_permissions() {
    log "Configuring user permissions..."
    
    # Create security groups
    if ! getent group security > /dev/null 2>&1; then
        groupadd security
    fi
    
    if ! getent group mobile > /dev/null 2>&1; then
        groupadd mobile
    fi
    
    # Configure sudo permissions
    cat > /etc/sudoers.d/security << 'EOF'
# Security permissions
%security ALL=(ALL) NOPASSWD: /usr/bin/aa-status
%security ALL=(ALL) NOPASSWD: /usr/bin/aa-enforce
%security ALL=(ALL) NOPASSWD: /usr/bin/aa-complain
%security ALL=(ALL) NOPASSWD: /usr/sbin/ufw
%mobile ALL=(ALL) NOPASSWD: /usr/bin/nmcli
%mobile ALL=(ALL) NOPASSWD: /usr/bin/mmcli
EOF
    
    # Set file permissions
    chmod 600 /etc/shadow
    chmod 600 /etc/gshadow
    chmod 644 /etc/passwd
    chmod 644 /etc/group
    
    # Secure temporary directories
    chmod 1777 /tmp
    chmod 1777 /var/tmp
    
    log "User permissions configured"
}

# Security monitoring
setup_monitoring() {
    log "Setting up security monitoring..."
    
    # Install monitoring tools
    pacman -S audit rkhunter chkrootkit --noconfirm
    
    # Configure auditd
    cat > /etc/audit/rules.d/audit.rules << 'EOF'
# Audit rules
-a always,exit -F arch=b64 -S execve -k exec
-a always,exit -F arch=b32 -S execve -k exec
-a always,exit -F arch=b64 -S open,openat,open_by_handle_at -k open
-a always,exit -F arch=b32 -S open,openat,open_by_handle_at -k open
-a always,exit -F arch=b64 -S connect,bind,listen,accept -k network
-a always,exit -F arch=b32 -S connect,bind,listen,accept -k network
-a always,exit -F arch=b64 -S chmod,chown,fchmod,fchown,lchmod,lchown -k perm_mod
-a always,exit -F arch=b32 -S chmod,chown,fchmod,fchown,lchmod,lchown -k perm_mod
EOF
    
    # Enable auditd
    systemctl enable auditd
    systemctl start auditd
    
    # Configure log monitoring
    cat > /etc/logrotate.d/security << 'EOF'
/var/log/audit/audit.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 600 root root
    postrotate
        /usr/sbin/service auditd restart
    endscript
}
EOF
    
    log "Security monitoring setup completed"
}

# Security updates
setup_updates() {
    log "Setting up automatic security updates..."
    
    # Install update tools
    pacman -S pacman-contrib --noconfirm
    
    # Configure automatic updates
    cat > /etc/systemd/system/security-update.service << 'EOF'
[Unit]
Description=Security Package Update
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/bin/pacman -Syu --noconfirm --needed
ExecStart=/usr/bin/systemctl reboot
EOF
    
    cat > /etc/systemd/system/security-update.timer << 'EOF'
[Unit]
Description=Weekly Security Update
Requires=security-update.service

[Timer]
OnCalendar=weekly
Persistent=true

[Install]
WantedBy=timers.target
EOF
    
    # Enable automatic updates
    systemctl enable security-update.timer
    systemctl start security-update.timer
    
    log "Automatic security updates configured"
}

# Security audit
security_audit() {
    log "Performing security audit..."
    
    # Check open ports
    echo "Open ports:"
    ss -tuln
    
    # Check running services
    echo "Running services:"
    systemctl list-units --type=service --state=running
    
    # Check AppArmor status
    echo "AppArmor status:"
    aa-status
    
    # Check firewall status
    echo "Firewall status:"
    ufw status verbose
    
    # Check user accounts
    echo "User accounts:"
    getent passwd | grep -E "^[^:]*:[0-9]{4,}:"
    
    # Check file permissions
    echo "Critical file permissions:"
    ls -la /etc/shadow /etc/passwd /etc/gshadow /etc/group
    
    log "Security audit completed"
}

# Main function
main() {
    case "$1" in
        configure)
            configure_security
            ;;
        monitor)
            setup_monitoring
            ;;
        updates)
            setup_updates
            ;;
        audit)
            security_audit
            ;;
        all)
            configure_security
            setup_monitoring
            setup_updates
            security_audit
            ;;
        *)
            echo "Usage: $0 {configure|monitor|updates|audit|all}"
            echo ""
            echo "Commands:"
            echo "  configure - Configure security settings"
            echo "  monitor   - Setup security monitoring"
            echo "  updates   - Setup automatic updates"
            echo "  audit     - Perform security audit"
            echo "  all       - Run all security tasks"
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
