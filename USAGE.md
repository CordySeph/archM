# ArchM Usage Guide

## Quick Start

### 1. Build System
```bash
# Build the mobile OS
./build.sh

# This creates archm.img (4GB disk image)
```

### 2. Install to Device
```bash
# List available devices
lsblk

# Install to SD card or eMMC
sudo ./install.sh -d /dev/sdX -i archm.img
```

### 3. Boot Device
- Insert SD card into device
- Power on and select ArchM from boot menu
- Login: `user` / `archm`

## System Configuration

### Network Setup
```bash
# Enable mobile broadband
nmcli connection add type gsm ifname cdc-wdm0 apn "internet"

# Connect to WiFi
nmcli device wifi connect "SSID" password "PASSWORD"
```

### Telephony Setup
```bash
# Configure modem
sudo systemctl enable ModemManager
sudo systemctl start ModemManager

# Test modem
mmcli -m 0

# Make calls (using Calls app)
calls
```

### Display Configuration
```bash
# Switch between Phosh and Sway
# Edit /etc/gdm/custom.conf
# Set Wayland session

# Configure touch screen
sudo cp /etc/libinput/local-overrides.quirks /etc/libinput/
```

## Development

### Adding Applications
```bash
# Install from Arch repositories
pacman -S app-name

# Install AUR packages
yay -S aur-package-name
```

### Custom Kernel
```bash
# Build custom kernel
cd /usr/src/linux
make menuconfig
make -j$(nproc)
make modules_install install
```

### Device Support
```bash
# Add new device
mkdir device-configs/new-device
# Copy and modify templates
```

## Troubleshooting

### Common Issues

**Modem not detected**
```bash
# Check kernel modules
lsmod | grep qc_*

# Enable debugging
echo 'debug' > /sys/module/usbcore/parameters/quirks
```

**Touch screen not working**
```bash
# Check input devices
libinput-list-devices

# Calibrate touch screen
xinput_calibrator
```

**Display issues**
```bash
# Check Wayland compositor
sway -d

# Switch to X11 (fallback)
startx
```

**Audio problems**
```bash
# Check audio devices
pactl list sinks

# Restart audio
systemctl restart pulseaudio
```

### Logs
```bash
# System logs
journalctl -f

# Modem logs
journalctl -u ModemManager

# Display logs
journalctl -u gdm
```

## Hardware Compatibility

### Supported Processors
- Qualcomm Snapdragon 845/855/865/765G
- MediaTek Helio P35/G70/Dimensity series
- Rockchip RK3399

### Supported Modems
- Qualcomm MDM9206/MDM9607
- MediaTek T700/T750
- Quectel EC25/EP06

### Supported Displays
- MIPI DSI panels
- eDP panels
- HDMI (development boards)

## Security

### Default Passwords
- Change immediately after first boot:
```bash
passwd
passwd user
```

### Encryption
```bash
# Enable full disk encryption
cryptsetup luksFormat /dev/sdX2
cryptsetup open /dev/sdX2 cryptroot
```

### AppArmor
```bash
# Check status
aa-status

# Enable profiles
aa-enforce /etc/apparmor.d/*
```

## Performance Optimization

### Power Management
```bash
# Enable power saving
sudo tlp start

# Configure CPU governor
echo 'powersave' > /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
```

### Memory Management
```bash
# Enable zram
sudo systemctl enable zram-generator

# Configure swap
sudo swapon /dev/zram0
```

### Storage Optimization
```bash
# Use f2fs for better flash performance
mkfs.f2fs /dev/sdX2
```

## Community

### Getting Help
- GitHub Issues: Report bugs and request features
- Wiki: Documentation and guides
- Forums: Community discussions

### Contributing
- Fork the repository
- Create feature branches
- Submit pull requests
- Follow coding standards

## Roadmap

### Version 1.0
- [x] Base system
- [x] Kernel configuration
- [x] Display support
- [x] Telephony framework
- [ ] Device drivers
- [ ] UI optimization

### Version 1.1
- [ ] More device support
- [ ] Performance improvements
- [ ] Security enhancements
- [ ] Additional applications

### Version 2.0
- [ ] 5G support
- [ ] Advanced camera features
- [ ] AI/ML integration
- [ ] Container support
