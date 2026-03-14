#!/bin/bash

# ArchM Installation Script
# Install mobile OS to device

set -e

# Configuration
DEVICE=""
ROOT_PARTITION=""
BOOT_PARTITION=""
IMAGE_NAME="archm.img"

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

# Show help
show_help() {
    echo "ArchM Installation Script"
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -d, --device DEVICE       Target device (e.g., /dev/sdX)"
    echo "  -i, --image IMAGE         Image file to install (default: archm.img)"
    echo "  -h, --help                Show this help message"
    echo ""
    echo "Example:"
    echo "  $0 -d /dev/sdb -i archm.img"
}

# Parse arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            -d|--device)
                DEVICE="$2"
                shift 2
                ;;
            -i|--image)
                IMAGE_NAME="$2"
                shift 2
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                error "Unknown option: $1"
                ;;
        esac
    done
    
    if [ -z "$DEVICE" ]; then
        error "Device not specified. Use -d or --device"
    fi
    
    if [ ! -b "$DEVICE" ]; then
        error "Device $DEVICE does not exist or is not a block device"
    fi
    
    if [ ! -f "$IMAGE_NAME" ]; then
        error "Image file $IMAGE_NAME not found"
    fi
}

# Check dependencies
check_dependencies() {
    log "Checking dependencies..."
    
    local deps=("lsblk" "parted" "mkfs.ext4" "dd")
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            error "Missing dependency: $dep"
        fi
    done
    
    log "Dependencies check passed"
}

# Show device information
show_device_info() {
    log "Target device: $DEVICE"
    lsblk -f "$DEVICE"
    echo ""
    
    warn "This will erase all data on $DEVICE"
    read -p "Continue? (y/N): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log "Installation cancelled"
        exit 0
    fi
}

# Partition device
partition_device() {
    log "Partitioning device $DEVICE..."
    
    # Create new partition table
    parted -s "$DEVICE" mklabel gpt
    
    # Create boot partition (512MB)
    parted -s "$DEVICE" mkpart primary fat32 1MiB 513MiB
    parted -s "$DEVICE" set 1 boot on
    parted -s "$DEVICE" set 1 esp on
    
    # Create root partition (remaining space)
    parted -s "$DEVICE" mkpart primary ext4 513MiB 100%
    
    # Get partition names
    BOOT_PARTITION="${DEVICE}1"
    ROOT_PARTITION="${DEVICE}2"
    
    # Wait for partitions to be ready
    sleep 2
    
    log "Partitions created:"
    lsblk -f "$DEVICE"
}

# Format partitions
format_partitions() {
    log "Formatting partitions..."
    
    # Format boot partition
    mkfs.vfat -F 32 "$BOOT_PARTITION"
    
    # Format root partition
    mkfs.ext4 -F "$ROOT_PARTITION"
    
    log "Partitions formatted"
}

# Mount filesystems
mount_filesystems() {
    log "Mounting filesystems..."
    
    # Create mount points
    mkdir -p /mnt/archm/boot
    
    # Mount root partition
    mount "$ROOT_PARTITION" /mnt/archm
    
    # Mount boot partition
    mount "$BOOT_PARTITION" /mnt/archm/boot
    
    log "Filesystems mounted"
}

# Install system
install_system() {
    log "Installing system to device..."
    
    # Extract image to device
    if [[ "$IMAGE_NAME" == *.img ]]; then
        log "Copying image file to device..."
        dd if="$IMAGE_NAME" of="$ROOT_PARTITION" bs=4M status=progress
        sync
    else
        error "Unsupported image format"
    fi
    
    log "System installed"
}

# Configure boot loader
configure_bootloader() {
    log "Configuring boot loader..."
    
    # Install GRUB for ARM64 UEFI
    arch-chroot /mnt/archm /bin/bash << 'EOF'
# Install GRUB (ARM64 version)
grub-install --target=arm64-efi --efi-directory=/boot --bootloader-id=archm --removable

# Generate GRUB config
grub-mkconfig -o /boot/grub/grub.cfg
EOF
}

# Configure system
configure_system() {
    log "Configuring system..."
    
    arch-chroot /mnt/archm /bin/bash << 'EOF'
# Set timezone
ln -sf /usr/share/zoneinfo/UTC /etc/localtime

# Set hostname
echo "archm-mobile" > /etc/hostname

# Generate locale
echo "en_US.UTF-8 UTF-8" > /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

# Create user
useradd -m -G wheel,audio,video,input,network,rfkill -s /bin/bash user
echo "user:archm" | chpasswd

# Configure sudo
echo "%wheel ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/wheel

# Enable services
systemctl enable NetworkManager
systemctl enable ModemManager
systemctl enable bluetooth
systemctl enable systemd-timesyncd
systemctl enable phosh

# Configure display manager
systemctl enable gdm
EOF
    
    log "System configured"
}

# Cleanup
cleanup() {
    log "Cleaning up..."
    
    # Unmount filesystems
    if [ -d "/mnt/archm/boot" ]; then
        umount /mnt/archm/boot || true
    fi
    
    if [ -d "/mnt/archm" ]; then
        umount /mnt/archm || true
        rmdir /mnt/archm || true
    fi
    
    log "Cleanup completed"
}

# Installation complete
installation_complete() {
    log "Installation completed successfully!"
    echo ""
    echo "System installed on: $DEVICE"
    echo "Boot partition: $BOOT_PARTITION"
    echo "Root partition: $ROOT_PARTITION"
    echo ""
    echo "Next steps:"
    echo "1. Reboot the device"
    echo "2. Select ArchM from boot menu"
    echo "3. Login with user: user, password: archm"
    echo "4. Configure network and telephony"
    echo ""
    warn "Remember to change default passwords!"
}

# Main installation function
main() {
    log "Starting ArchM installation..."
    
    parse_args "$@"
    check_dependencies
    show_device_info
    partition_device
    format_partitions
    mount_filesystems
    install_system
    configure_bootloader
    configure_system
    cleanup
    installation_complete
    
    log "ArchM installation completed!"
}

# Handle cleanup on exit
trap cleanup EXIT

# Run main function
main "$@"
