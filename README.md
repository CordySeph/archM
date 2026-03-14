# ArchM - Mobile OS based on Arch Linux

A project to create a Mobile Operating System using Arch Linux as the base system.

## Goals
- Use Arch Linux as the base system
- Support 4G/5G communication
- Support voice calls and SMS
- Functional parity with standard Arch Linux
- Optimized for mobile hardware performance

## Architecture
```
┌─────────────────────────────────────┐
│           Applications (GTK/Qt)      │
├─────────────────────────────────────┤
│        Display Server (Wayland)      │
├─────────────────────────────────────┤
│    Telephony (ModemManager/ofono)    │
├─────────────────────────────────────┤
│    Network (NetworkManager + 4G/5G)  │
├─────────────────────────────────────┤
│         Arch Linux ARM Base          │
├─────────────────────────────────────┤
│           Custom Kernel              │
└─────────────────────────────────────┘
```

## Components
- **Base**: Arch Linux ARM
- **Kernel**: Custom Linux kernel with mobile drivers
- **Display**: Wayland + Phosh/Sway
- **Telephony**: ModemManager, ofono
- **Networking**: NetworkManager with mobile broadband
- **Audio**: PulseAudio/PipeWire with telephony support
- **UI**: Mobile-optimized desktop environment

## Hardware Support
- Qualcomm Snapdragon processors
- MediaTek processors  
- 4G/5G modems (Qualcomm, MediaTek)
- Touch displays
- GPS, WiFi, Bluetooth
- Camera, sensors

## Development Status
- [x] Project planning
- [x] Base system setup
- [x] Kernel configuration
- [x] Display server setup
- [x] Telephony integration
- [x] Network configuration
- [x] UI optimization
- [x] Build system
