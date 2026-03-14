# ArchM Architecture Documentation

## System Components

### 1. Base System
- **Distribution**: Arch Linux ARM
- **Package Manager**: pacman
- **Init System**: systemd
- **C Library**: glibc

### 2. Kernel
- **Base**: Linux kernel
- **Architecture**: ARM64 (aarch64)
- **Mobile Drivers**: 
  - Qualcomm MSM drivers
  - MediaTek drivers
  - Touchscreen drivers
  - Sensor drivers
  - Camera drivers
  - Modem drivers

### 3. Display System
- **Display Server**: Wayland
- **Compositor**: Phosh (primary) / Sway (alternative)
- **Graphics**: Mesa with mobile GPU drivers
  - Adreno (Qualcomm)
  - Mali (ARM/MediaTek)

### 4. Telephony Stack
```
Applications (Dialer, SMS, Contacts)
           ↓
    Telephony Services
           ↓
ModemManager ← ofono
           ↓
   Kernel Modem Drivers
           ↓
    Hardware Modem
```

### 5. Network Stack
```
Applications
    ↓
NetworkManager
    ↓
┌─────────────┬─────────────┬─────────────┐
│    WiFi     │   4G/5G     │  Bluetooth  │
└─────────────┴─────────────┴─────────────┘
    ↓            ↓            ↓
  wpa_supplicant  ModemManager  BlueZ
```

## Key Technologies

### Telephony
- **ModemManager**: Control mobile broadband modems
- **ofono**: Telephony framework
- **pulseaudio**: Audio routing for calls
- **rtcom**: Communication services

### Mobile Integration
- **upower**: Power management
- **udev**: Device management
- **systemd**: Service management
- **dbus**: Inter-process communication

### UI Framework
- **GTK4**: Primary UI toolkit
- **Qt6**: Alternative toolkit
- **libhandy**: Mobile GTK widgets
- **phosh**: Mobile shell

## File System Structure
```
/
├── boot/          # Kernel and boot config
├── usr/           # System programs
├── etc/           # Configuration
├── var/           # Variable data
├── opt/           # Optional software
└── home/          # User data
```

## Security Model
- **AppArmor**: Mandatory access control
- **SELinux**: Alternative MAC
- **Secure Boot**: Verified boot
- **Encryption**: Full disk encryption
