#!/bin/bash

# ArchM Emulator Runner
# Optimized for mobile UI and GPU acceleration

set -e

# Configuration
IMAGE_NAME="../output/archm.img"
MEMORY="2G"
CPUS="4"
UEFI_FD="../build/QEMU_EFI.fd"
VARS_FD="../build/QEMU_VARS.fd"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# Check dependencies
check_deps() {
    log "Checking emulator dependencies..."
    for dep in qemu-system-aarch64; do
        if ! command -v "$dep" &> /dev/null; then
            error "Missing dependency: $dep. Please install qemu-system-aarch64."
        fi
    done
}

# Download UEFI firmware if missing
check_firmware() {
    if [ ! -f "$UEFI_FD" ]; then
        log "Downloading AAVMF (ARM64 UEFI) firmware..."
        # Note: In a real scenario, we'd use pacman or apt. 
        # Here we assume it's available or provides a placeholder link.
        warn "UEFI firmware not found at $UEFI_FD. Searching system paths..."
        
        # Common paths on Arch/Ubuntu
        SYSTEM_FD="/usr/share/AAVMF/AAVMF_CODE.fd"
        [ -f "/usr/share/qemu-efi-aarch64/QEMU_EFI.fd" ] && SYSTEM_FD="/usr/share/qemu-efi-aarch64/QEMU_EFI.fd"
        
        if [ -f "$SYSTEM_FD" ]; then
            cp "$SYSTEM_FD" "$UEFI_FD"
            log "Firmware copied from system."
        else
            warn "Could not find UEFI firmware. QEMU might not boot."
        fi
    fi
}

# Prepare test image if missing
check_image() {
    if [ ! -f "$IMAGE_NAME" ]; then
        error "Image file not found: $IMAGE_NAME. Please run scripts/build.sh first."
    fi
}

# Main Execution
main() {
    check_deps
    check_firmware
    check_image

    log "Starting ArchM Emulator (ARM64)..."
    log "Display: Wayland/Phosh with VirGL acceleration"
    
    # QEMU Command with GPU acceleration and Mobile-optimized settings
    qemu-system-aarch64 \
        -M virt,gic-version=3 \
        -cpu cortex-a72 \
        -smp "$CPUS" \
        -m "$MEMORY" \
        -bios "$UEFI_FD" \
        -drive file="$IMAGE_NAME",format=raw,if=virtio \
        -device virtio-gpu-pci,virgl=on,xres=1080,yres=2280 \
        -display gtk,gl=on \
        -device virtio-net-pci,netdev=net0 \
        -netdev user,id=net0,hostfwd=tcp::2222-:22 \
        -device virtio-mouse-pci \
        -device virtio-keyboard-pci \
        -device virtio-tablet-pci \
        -device qemu-xhci \
        -device usb-kbd \
        -device usb-tablet \
        -serial mon:stdio \
        -full-screen
}

main "$@"
