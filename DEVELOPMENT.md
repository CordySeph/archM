# Development Environment Setup

## Linux Requirements

### Recommended Systems
- **Arch Linux** (Primary) - Native pacman support
- **Ubuntu 20.04+** - With additional packages
- **Fedora 34+** - With development tools
- **Manjaro/EndeavourOS** - Arch-based distros

### Required Packages

#### Arch Linux
```bash
# Install build tools
sudo pacman -S base-devel arch-install-scripts

# Install dependencies
sudo pacman -S git parted gptfdisk dosfstools
sudo pacman -S qemu libvirt virt-manager
sudo pacman -S docker podman
sudo pacman -S cross-compiler aarch64-linux-gnu-gcc
sudo pacman -S arm-none-eabi-gcc arm-none-eabi-binutils
```

#### Ubuntu/Debian
```bash
# Install build tools
sudo apt update
sudo apt install build-essential git

# Install system tools
sudo apt install parted gdisk dosfstools
sudo apt install qemu-kvm libvirt-daemon-system virt-manager
sudo apt install docker.io podman

# Install cross-compilers
sudo apt install gcc-aarch64-linux-gnu
sudo apt install gcc-arm-linux-gnueabihf
sudo apt install gcc-arm-none-eabi
```

#### Fedora
```bash
# Install development tools
sudo dnf groupinstall "Development Tools"
sudo dnf install git

# Install system tools
sudo dnf install parted gdisk dosfstools
sudo dnf install qemu-kvm libvirt virt-manager
sudo dnf install docker podman

# Install cross-compilers
sudo dnf install gcc-aarch64-linux-gnu
sudo dnf install gcc-arm-linux-gnueabihf
sudo dnf install gcc-arm-none-eabi
```

## Development Tools

### 1. Virtualization (for testing)
```bash
# Enable KVM
sudo modprobe kvm
sudo modprobe kvm_intel  # Intel CPUs
sudo modprobe kvm_amd    # AMD CPUs

# Add user to libvirt group
sudo usermod -aG libvirt $USER
sudo usermod -aG kvm $USER
```

### 2. Container Support
```bash
# Docker setup
sudo systemctl enable docker
sudo systemctl start docker
sudo usermod -aG docker $USER

# Podman setup (rootless)
podman system migrate
```

### 3. Cross-Compilation
```bash
# Verify cross-compilers
aarch64-linux-gnu-gcc --version
arm-linux-gnueabihf-gcc --version
arm-none-eabi-gcc --version
```

## Build Environment

### Directory Structure
```
archm/
├── build/              # Build artifacts
├── src/               # Source code
├── device-configs/    # Device configurations
├── patches/           # Kernel patches
├── scripts/           # Build scripts
└── output/            # Generated images
```

### Environment Variables
```bash
# Add to ~/.bashrc or ~/.zshrc
export ARCHM_ROOT="$HOME/archm"
export ARCHM_BUILD="$ARCHM_ROOT/build"
export ARCHM_OUTPUT="$ARCHM_ROOT/output"
export CROSS_COMPILE=aarch64-linux-gnu-
export ARCH=arm64

# Create directories
mkdir -p "$ARCHM_ROOT"/{build,src,patches,output}
```

## Kernel Development

### 1. Get Kernel Source
```bash
# Get mainline kernel
git clone https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git
cd linux

# Or get Arch Linux kernel
git clone https://github.com/archlinux/linux.git
cd linux
```

### 2. Configure for ARM64
```bash
# Use ArchM config
cp ../kernel.config .config

# Or start from scratch
make ARCH=arm64 defconfig
make ARCH=arm64 menuconfig
```

### 3. Build Kernel
```bash
# Build for ARM64
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j$(nproc)

# Build modules
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- modules_install INSTALL_MOD_PATH=output

# Build device tree
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- dtbs
```

## Device Tree Development

### 1. Device Tree Compiler
```bash
# Install dtc
sudo pacman -S dtc  # Arch
sudo apt install device-tree-compiler  # Ubuntu
sudo dnf install dtc  # Fedora
```

### 2. Compile Device Tree
```bash
# Compile DTS to DTB
dtc -I dts -O dtb -o device.dtb device.dts

# Decompile DTB to DTS
dtc -I dtb -O dts -o device.dts device.dtb
```

## Testing Environment

### 1. QEMU Emulation
```bash
# Create test image
qemu-img create -f raw archm-test.img 4G

# Boot with QEMU
qemu-system-aarch64 \
  -M virt \
  -cpu cortex-a72 \
  -m 2G \
  -bios QEMU_EFI.fd \
  -hda archm-test.img \
  -netdev user,id=net0 \
  -device virtio-net-pci,netdev=net0 \
  -serial mon:stdio
```

### 2. Docker Build Environment
```bash
# Create Dockerfile
cat > Dockerfile << 'EOF'
FROM archlinux:base

# Install dependencies
RUN pacman -Syu --noconfirm base-devel arch-install-scripts
RUN pacman -Syu --noconfirm git parted gptfdisk dosfstools
RUN pacman -Syu --noconfirm cross-compiler aarch64-linux-gnu

# Set working directory
WORKDIR /archm

# Copy source
COPY . .

# Build script
CMD ["./build.sh"]
EOF

# Build and run
docker build -t archm-builder .
docker run --privileged -v $(pwd):/archm archm-builder
```

## Debugging Tools

### 1. GDB for ARM64
```bash
# Install GDB multiarch
sudo pacman -S gdb  # Arch
sudo apt install gdb-multiarch  # Ubuntu

# Debug kernel
aarch64-linux-gnu-gdb vmlinux
```

### 2. Serial Console
```bash
# Connect to serial console
sudo picocom /dev/ttyUSB0 -b 115200
# or
sudo minicom -D /dev/ttyUSB0 -b 115200
```

### 3. Network Debugging
```bash
# SSH into device
ssh user@device-ip

# Port forwarding for debugging
ssh -L 2222:localhost:22 user@device-ip
```

## IDE Setup

### 1. VS Code
```bash
# Install extensions
code --install extension-id=ms-vscode.cpptools
code --install extension-id=ms-python.python
code --install extension-id=ms-vscode.cmake-tools
```

### 2. Vim/Neovim
```bash
# Install plugins for kernel development
# - vim-syntastic
# - vim-clang-format
# - vim-gitgutter
```

## Continuous Integration

### GitHub Actions
```yaml
name: Build ArchM
on: [push, pull_request]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v2
    - name: Install dependencies
      run: |
        sudo apt update
        sudo apt install build-essential git parted gdisk
    - name: Build system
      run: ./build.sh
```

## Performance Monitoring

### 1. System Resources
```bash
# Monitor build performance
htop
iotop
nethogs
```

### 2. Build Time Analysis
```bash
# Time the build process
time ./build.sh

# Detailed timing
./build.sh 2>&1 | tee build.log
```

## Troubleshooting

### Common Issues

**Cross-compilation errors**
```bash
# Check cross-compiler
aarch64-linux-gnu-gcc --version

# Check environment
echo $CROSS_COMPILE
echo $ARCH
```

**Permission issues**
```bash
# Fix permissions
sudo chown -R $USER:$USER $ARCHM_ROOT
sudo chmod +x scripts/*.sh
```

**Missing dependencies**
```bash
# Check packages
pacman -Qk base-devel
pacman -Qk arch-install-scripts
```

## Best Practices

1. **Use containers** for reproducible builds
2. **Version control** all configurations
3. **Automate testing** with CI/CD
4. **Document changes** thoroughly
5. **Backup regularly** important files
6. **Use proper permissions** for security
7. **Monitor resources** during builds
8. **Test on real hardware** before release
