#!/bin/bash

# ArchM Development Environment Setup Script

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

# Detect distribution
detect_distro() {
    if [ -f /etc/arch-release ]; then
        echo "arch"
    elif [ -f /etc/debian_version ]; then
        echo "debian"
    elif [ -f /etc/fedora-release ]; then
        echo "fedora"
    else
        echo "unknown"
    fi
}

# Install dependencies for Arch Linux
install_arch_deps() {
    log "Installing dependencies for Arch Linux..."
    
    # Base development tools
    sudo pacman -S --needed --noconfirm \
        base-devel \
        arch-install-scripts \
        git \
        parted \
        gptfdisk \
        dosfstools \
        qemu \
        libvirt \
        virt-manager \
        docker \
        podman
    
    # Cross-compilation tools
    sudo pacman -S --needed --noconfirm \
        aarch64-linux-gnu-gcc \
        aarch64-linux-gnu-binutils \
        arm-none-eabi-gcc \
        arm-none-eabi-binutils
    
    # Additional tools
    sudo pacman -S --needed --noconfirm \
        dtc \
        qemu-user-static \
        binfmt-support
    
    # Enable services
    sudo systemctl enable libvirtd
    sudo systemctl enable docker
    
    # Add user to groups
    sudo usermod -aG libvirt,kvm,docker $USER
}

# Install dependencies for Debian/Ubuntu
install_debian_deps() {
    log "Installing dependencies for Debian/Ubuntu..."
    
    # Update package list
    sudo apt update
    
    # Base development tools
    sudo apt install --yes \
        build-essential \
        git \
        parted \
        gdisk \
        dosfstools \
        qemu-kvm \
        libvirt-daemon-system \
        virt-manager \
        docker.io \
        podman
    
    # Cross-compilation tools
    sudo apt install --yes \
        gcc-aarch64-linux-gnu \
        binutils-aarch64-linux-gnu \
        gcc-arm-linux-gnueabihf \
        binutils-arm-linux-gnueabihf \
        gcc-arm-none-eabi \
        binutils-arm-none-eabi
    
    # Additional tools
    sudo apt install --yes \
        device-tree-compiler \
        qemu-user-static \
        binfmt-support
    
    # Enable services
    sudo systemctl enable libvirtd
    sudo systemctl enable docker
    
    # Add user to groups
    sudo usermod -aG libvirt,kvm,docker $USER
}

# Install dependencies for Fedora
install_fedora_deps() {
    log "Installing dependencies for Fedora..."
    
    # Base development tools
    sudo dnf groupinstall --yes -y "Development Tools"
    sudo dnf install --yes \
        git \
        parted \
        gdisk \
        dosfstools \
        qemu-kvm \
        libvirt-daemon \
        virt-manager \
        docker \
        podman
    
    # Cross-compilation tools
    sudo dnf install --yes \
        gcc-aarch64-linux-gnu \
        binutils-aarch64-linux-gnu \
        gcc-arm-linux-gnueabihf \
        binutils-arm-linux-gnueabihf \
        gcc-arm-none-eabi \
        binutils-arm-none-eabi
    
    # Additional tools
    sudo dnf install --yes \
        dtc \
        qemu-user-static \
        binfmt-support
    
    # Enable services
    sudo systemctl enable libvirtd
    sudo systemctl enable docker
    
    # Add user to groups
    sudo usermod -aG libvirt,kvm,docker $USER
}

# Create directory structure
create_directories() {
    log "Creating directory structure..."
    
    # Create main directories
    mkdir -p src/{kernel,uboot,firmware}
    mkdir -p build/{kernel,rootfs,image}
    mkdir -p output/{images,packages,logs}
    mkdir -p patches/{kernel,uboot,apps}
    mkdir -p device-configs
    mkdir -p testing
    mkdir -p docs
    
    # Create workspace directory
    mkdir -p ~/archm-workspace
    
    log "Directory structure created"
}

# Setup environment variables
setup_environment() {
    log "Setting up environment variables..."
    
    # Create environment file
    cat > ~/.archm-env << 'EOF'
# ArchM Development Environment
export ARCHM_ROOT="$HOME/archm"
export ARCHM_BUILD="$ARCHM_ROOT/build"
export ARCHM_SRC="$ARCHM_ROOT/src"
export ARCHM_OUTPUT="$ARCHM_ROOT/output"
export ARCHM_PATCHES="$ARCHM_ROOT/patches"

# Cross-compilation
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export CC=aarch64-linux-gnu-gcc
export CXX=aarch64-linux-gnu-g++

# Build options
export MAKEFLAGS="-j$(nproc)"
export KBUILD_OUTPUT="$ARCHM_BUILD/kernel"

# QEMU
export QEMU_CPU=cortex-a72
export QEMU_SYSTEM="qemu-system-aarch64"

# Paths
export PATH="$PATH:$ARCHM_ROOT/scripts"
export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:$ARCHM_ROOT/lib"
EOF
    
    # Add to shell profile
    if [ -f ~/.bashrc ]; then
        if ! grep -q "archm-env" ~/.bashrc; then
            echo "source ~/.archm-env" >> ~/.bashrc
        fi
    fi
    
    if [ -f ~/.zshrc ]; then
        if ! grep -q "archm-env" ~/.zshrc; then
            echo "source ~/.archm-env" >> ~/.zshrc
        fi
    fi
    
    log "Environment variables configured"
}

# Setup Git configuration
setup_git() {
    log "Setting up Git configuration..."
    
    # Configure Git if not already configured
    if [ -z "$(git config --global user.name)" ]; then
        echo "Please enter your name for Git configuration:"
        read -r git_name
        git config --global user.name "$git_name"
    fi
    
    if [ -z "$(git config --global user.email)" ]; then
        echo "Please enter your email for Git configuration:"
        read -r git_email
        git config --global user.email "$git_email"
    fi
    
    # Set default branch
    git config --global init.defaultBranch main
    
    log "Git configuration completed"
}

# Setup QEMU and KVM
setup_virtualization() {
    log "Setting up virtualization..."
    
    # Load kernel modules
    sudo modprobe kvm
    if grep -q "Intel" /proc/cpuinfo; then
        sudo modprobe kvm_intel
    elif grep -q "AMD" /proc/cpuinfo; then
        sudo modprobe kvm_amd
    fi
    
    # Enable binfmt for cross-architecture
    if [ -f /proc/sys/fs/binfmt_misc/status ]; then
        echo ':arm:M::\x7fELF\x01\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\x28\x00:\xff\xff\xff\xff\xff\xff\xff\xff\x00\xff\xff\xff\xff\xff\xff\xff\xff\xfe\xff\xff\xff:/usr/bin/qemu-arm-static:' | sudo tee /proc/sys/fs/binfmt_misc/register
        echo ':arm64:M::\x7fELF\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\xb7\x00:\xff\xff\xff\xff\xff\xff\xff\x00\x00\xff\xff\xff\xff\xff\xff\xff\xff\xfe\xff\xff:/usr/bin/qemu-aarch64-static:' | sudo tee /proc/sys/fs/binfmt_misc/register
    fi
    
    log "Virtualization setup completed"
}

# Download kernel source
download_kernel() {
    log "Downloading kernel source..."
    
    if [ ! -d "src/kernel" ]; then
        # Clone mainline kernel
        git clone https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git src/kernel
    else
        # Update existing kernel
        cd src/kernel
        git pull origin main
        cd ../..
    fi
    
    log "Kernel source downloaded"
}

# Setup build tools
setup_build_tools() {
    log "Setting up build tools..."
    
    # Create build scripts directory
    mkdir -p scripts
    
    # Create common build script
    cat > scripts/common.sh << 'EOF'
#!/bin/bash

# Common build functions for ArchM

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

# Check if cross-compilation is available
check_cross_compile() {
    if ! command -v aarch64-linux-gnu-gcc &> /dev/null; then
        error "Cross-compiler not found. Please install aarch64-linux-gnu-gcc"
    fi
}

# Build kernel with cross-compilation
build_kernel() {
    local kernel_dir="$1"
    local config="$2"
    
    check_cross_compile
    
    cd "$kernel_dir"
    
    if [ -n "$config" ]; then
        cp "$config" .config
    fi
    
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- olddefconfig
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j$(nproc)
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- modules_install INSTALL_MOD_PATH="$ARCHM_OUTPUT"
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- install
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- dtbs
    
    cd - > /dev/null
}

# Build U-Boot
build_uboot() {
    local uboot_dir="$1"
    local defconfig="$2"
    
    check_cross_compile
    
    cd "$uboot_dir"
    
    make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- "$defconfig"
    make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- -j$(nproc)
    
    cd - > /dev/null
}
EOF
    
    chmod +x scripts/common.sh
    
    log "Build tools setup completed"
}

# Create development scripts
create_dev_scripts() {
    log "Creating development scripts..."
    
    # Create clean script
    cat > scripts/clean.sh << 'EOF'
#!/bin/bash

# Clean build artifacts

log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log "Cleaning build artifacts..."

# Clean kernel build
if [ -d "src/kernel" ]; then
    cd src/kernel
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- clean
    make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- mrproper
    cd ../..
fi

# Clean build directory
rm -rf build/*

# Clean output
rm -rf output/*

log "Clean completed"
EOF
    
    # Create test script
    cat > scripts/test.sh << 'EOF'
#!/bin/bash

# Run tests

log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log "Running tests..."

if [ -f "testing/test-suite.sh" ]; then
    ./testing/test-suite.sh all
else
    echo "Test suite not found"
    exit 1
fi
EOF
    
    # Create deploy script
    cat > scripts/deploy.sh << 'EOF'
#!/bin/bash

# Deploy to device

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

if [ $# -eq 0 ]; then
    error "Usage: $0 <device> <image>"
fi

DEVICE="$1"
IMAGE="$2"

if [ ! -b "$DEVICE" ]; then
    error "Device $DEVICE does not exist"
fi

if [ ! -f "$IMAGE" ]; then
    error "Image $IMAGE does not exist"
fi

log "Deploying $IMAGE to $DEVICE..."

# Flash image
sudo dd if="$IMAGE" of="$DEVICE" bs=4M status=progress
sync

log "Deployment completed"
EOF
    
    chmod +x scripts/*.sh
    
    log "Development scripts created"
}

# Main setup function
main() {
    log "Setting up ArchM development environment..."
    
    # Detect distribution
    local distro=$(detect_distro)
    log "Detected distribution: $distro"
    
    # Install dependencies
    case "$distro" in
        "arch")
            install_arch_deps
            ;;
        "debian")
            install_debian_deps
            ;;
        "fedora")
            install_fedora_deps
            ;;
        *)
            error "Unsupported distribution: $distro"
            ;;
    esac
    
    # Setup environment
    create_directories
    setup_environment
    setup_git
    setup_virtualization
    setup_build_tools
    create_dev_scripts
    
    # Download kernel source (optional)
    if [ "$1" != "--no-kernel" ]; then
        download_kernel
    fi
    
    log "Development environment setup completed!"
    log ""
    log "Next steps:"
    log "1. Source environment: source ~/.archm-env"
    log "2. Reboot to apply group changes"
    log "3. Start building: ./build.sh"
    log ""
    warn "Remember to log out and log back in to apply group changes!"
}

# Run main function
main "$@"
