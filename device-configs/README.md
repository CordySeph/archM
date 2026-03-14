# Device Configurations

This directory contains configuration files for specific mobile devices supported by ArchM.

## Supported Devices

### Qualcomm Snapdragon Devices
- **SDM845**: Snapdragon 845 (e.g., OnePlus 6/6T, Xiaomi Mi 8, Poco F1)
- **SDM855**: Snapdragon 855 (e.g., OnePlus 7/7T, Xiaomi Mi 9)
- **SM8150**: Snapdragon 865
- **SM8250**: Snapdragon 765G/865+

### MediaTek Devices
- **MT6765**: Helio P35
- **MT6771**: Helio G70
- **MT6885**: Dimensity 700
- **MT6893**: Dimensity 1200

### Rockchip Devices
- **RK3399**: Rockchip RK3399 (e.g., PinePhone Pro, PineTab)

## Device Configuration Structure

Each device has its own configuration script or directory containing:
- `kernel.config` - Device-specific kernel configuration
- `device-tree/` - Device tree source (DTS) files
- `modem.conf` - Modem and network settings
- `display.conf` - Display and GPU settings
- `audio.conf` - Audio routing and codec settings

## Adding New Device Support

To add support for a new device:
1. Create a new device configuration script in the appropriate vendor directory (e.g., `device-configs/vendor/my-device.sh`).
2. Define hardware-specific variables (CPU, Modem type, Display resolution).
3. Provide or reference a compatible kernel configuration.
4. Implement initialization functions for the modem, display, and sensors.
5. Test the configuration using the build system and test suite.

## Device Detection

The ArchM build system (`build.sh`) allows you to specify the target device configuration using the `-d` or `--device` flag. This ensures the generated OS image is optimized for the specific hardware.

Example:
```bash
./build.sh -d device-configs/qualcomm/sdm845.sh
```
