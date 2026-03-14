#!/bin/bash

# ArchM Build Script (Integrated)
# Build mobile OS based on Arch Linux

set -e

# Path Configuration (Relative to scripts/ directory)
ARCH="aarch64"
ROOTFS_DIR="../build/rootfs"
MOUNT_DIR="../build/mnt"
IMAGE_NAME="../output/archm.img"
IMAGE_SIZE="4G"
DEVICE_CONFIG=""
ENABLE_CROSS_COMPILE="true"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# Check dependencies
check_dependencies() {
    log "Checking host dependencies..."
    local deps=("pacstrap" "arch-chroot" "parted" "mkfs.ext4" "qemu-aarch64-static")
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            if [ "$dep" == "qemu-aarch64-static" ]; then
                warn "qemu-aarch64-static not found. Using qemu-user-static if available..."
                if ! command -v "qemu-user-static" &> /dev/null; then
                    error "Missing dependency: qemu-user-static/qemu-aarch64-static"
                fi
            else
                error "Missing dependency: $dep"
            fi
        fi
    done
}

# Create disk image
create_image() {
    log "Creating disk image: $IMAGE_NAME"
    mkdir -p ../output ../build
    [ -f "$IMAGE_NAME" ] && rm -f "$IMAGE_NAME"
    
    dd if=/dev/zero of="$IMAGE_NAME" bs=1 count=0 seek="$IMAGE_SIZE"
    parted -s "$IMAGE_NAME" mklabel gpt
    parted -s "$IMAGE_NAME" mkpart primary ext4 1MiB 100%
    
    LOOP_DEV=$(losetup -f --show -P "$IMAGE_NAME")
    mkfs.ext4 -F "${LOOP_DEV}p1"
    mkdir -p "$MOUNT_DIR"
    mount "${LOOP_DEV}p1" "$MOUNT_DIR"
    log "Disk image mounted at $MOUNT_DIR"
}

# Install base system
install_base() {
    log "Installing Arch Linux base system (aarch64)..."
    # Use our custom pacman.conf to ensure aarch64 packages are pulled
    pacstrap -C pacman-aarch64.conf -i "$MOUNT_DIR" base archlinux-keyring --noconfirm
    genfstab -U "$MOUNT_DIR" >> "$MOUNT_DIR/etc/fstab"
}

# Install ArchM packages
install_packages() {
    log "Installing ArchM packages from packages.txt..."
    if [ ! -f "packages.txt" ]; then error "packages.txt not found"; fi
    
    # Setup QEMU for cross-arch chroot
    if [ -f "/usr/bin/qemu-aarch64-static" ]; then
        mkdir -p "$MOUNT_DIR/usr/bin"
        cp /usr/bin/qemu-aarch64-static "$MOUNT_DIR/usr/bin/"
    fi
    
    grep -v '^#' packages.txt | grep -v '^$' > /tmp/packages_to_install.txt
    pacstrap -C pacman-aarch64.conf -i "$MOUNT_DIR" $(cat /tmp/packages_to_install.txt) --noconfirm
}

# Configure system
configure_system() {
    log "Configuring system and mobile features..."
    
    # Copy configuration scripts
    cp telephony-setup.sh "$MOUNT_DIR/tmp/"
    cp ui-config.sh "$MOUNT_DIR/tmp/"
    [ -f "../security/security-config.sh" ] && cp ../security/security-config.sh "$MOUNT_DIR/tmp/"
    [ -n "$DEVICE_CONFIG" ] && cp "$DEVICE_CONFIG" "$MOUNT_DIR/tmp/device-config.sh"

    arch-chroot "$MOUNT_DIR" /bin/bash << 'EOF'
echo "archm" > /etc/hostname
echo "en_US.UTF-8 UTF-8" > /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
ln -sf /usr/share/zoneinfo/UTC /etc/localtime

# Run mobile setups
chmod +x /tmp/*.sh
/tmp/telephony-setup.sh
/tmp/ui-config.sh
[ -f /tmp/security-config.sh ] && /tmp/security-config.sh configure
[ -f /tmp/device-config.sh ] && /tmp/device-config.sh init

# Enable Core Services
systemctl enable NetworkManager ModemManager bluetooth phosh
useradd -m -G wheel,audio,video,input -s /bin/bash user
echo "user:archm" | chpasswd
echo "%wheel ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/wheel
rm -rf /tmp/*.sh
EOF
}

# Cleanup
cleanup() {
    log "Cleaning up..."
    [ -d "$MOUNT_DIR" ] && umount -R "$MOUNT_DIR" || true
    [ -n "$LOOP_DEV" ] && losetup -d "$LOOP_DEV" || true
}

# Main execution
main() {
    trap cleanup EXIT
    check_dependencies
    create_image
    install_base
    install_packages
    configure_system
    cleanup
    log "Build Completed! Output: $IMAGE_NAME"
}

main "$@"
