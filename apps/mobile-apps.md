# Mobile Applications for ArchM

## Core Applications

### Telephony
- **Calls** - Phone dialer and call management
- **Chats** - SMS/MMS messaging
- **Contacts** - Contact management
- **Phone** - Basic phone functions

### Communication
- **Telegram Desktop** - Instant messaging
- **Signal Desktop** - Secure messaging
- **WhatsApp Web** - Web wrapper
- **Discord** - Voice and text chat

### Web & Internet
- **Epiphany (GNOME Web)** - Default web browser
- **Firefox** - Full-featured browser
- **Chromium** - Chrome-based browser
- **Tor Browser** - Privacy-focused browsing

### Media
- **GNOME Photos** - Photo management
- **Shotwell** - Photo organizer
- **VLC** - Media player
- **Rhythmbox** - Music player
- **GNOME Videos** - Video player

### Productivity
- **GNOME Office Suite**
  - **LibreOffice Writer** - Word processing
  - **LibreOffice Calc** - Spreadsheets
  - **LibreOffice Impress** - Presentations
- **GNOME Calendar** - Calendar app
- **GNOME Tasks** - Task management
- **GNOME Notes** - Note taking

### Maps & Navigation
- **GNOME Maps** - Maps and navigation
- **OpenStreetMap** - Map data
- **GPSD** - GPS daemon
- **Geoclue** - Geolocation service

### System Tools
- **GNOME Settings** - System configuration
- **GNOME Terminal** - Terminal emulator
- **GNOME System Monitor** - System monitoring
- **GNOME Disk Utility** - Disk management
- **GNOME Software** - Package management

## Mobile-Optimized Applications

### Launchers
- **Phosh Shell** - Mobile desktop environment
- **Sway** - Tiling window manager
- **KDE Plasma Mobile** - Alternative mobile shell

### Input Methods
- **GNOME On-Screen Keyboard** - Virtual keyboard
- **Fcitx5** - Input method framework
- **IBus** - Alternative input method

### File Management
- **GNOME Files** - File manager
- **KDE Dolphin** - Alternative file manager
- **Thunar** - Lightweight file manager

### Settings & Configuration
- **GNOME Control Center** - System settings
- **Mobile Settings** - Mobile-specific settings
- **Power Statistics** - Battery monitoring

## Development Tools

### Programming
- **GNOME Builder** - IDE for mobile development
- **VS Code** - Code editor
- **Vim** - Terminal editor
- **Emacs** - Advanced editor

### Terminal Tools
- **GNOME Terminal** - Terminal emulator
- **Tilix** - Terminal with tiling
- **Alacritty** - GPU-accelerated terminal

### Version Control
- **Git** - Version control
- **GitHub CLI** - GitHub command line
- **GitKraken** - Git GUI (optional)

## Security & Privacy

### Encryption
- **GNOME Keyring** - Password manager
- **KeePassXC** - Password database
- **VeraCrypt** - File encryption

### Privacy
- **Tor Browser** - Anonymous browsing
- **Privacy Badger** - Tracker blocker
- **uBlock Origin** - Ad blocker

## Games & Entertainment

### Games
- **GNOME Games** - Game emulator
- **Steam (Mobile)** - Gaming platform
- **Lutris** - Game launcher
- **Minecraft** - Popular game

### Emulators
- **RetroArch** - Multi-system emulator
- **Dolphin** - GameCube/Wii emulator
- **PPSSPP** - PSP emulator

## Custom Applications

### Custom Development
```bash
# Create mobile app template
mkdir -p ~/apps/my-app
cd ~/apps/my-app

# GTK4 mobile app template
cat > main.c << 'EOF'
#include <gtk/gtk.h>

static void activate(GtkApplication* app, gpointer user_data) {
    GtkWidget *window;
    GtkWidget *label;
    
    window = gtk_application_window_new(app);
    gtk_window_set_title(GTK_WINDOW(window), "My Mobile App");
    gtk_window_set_default_size(GTK_WINDOW(window), 300, 200);
    
    label = gtk_label_new("Hello, Mobile World!");
    gtk_window_set_child(GTK_WINDOW(window), label);
    
    gtk_window_present(GTK_WINDOW(window));
}

int main(int argc, char **argv) {
    GtkApplication *app;
    int status;
    
    app = gtk_application_new("org.example.myapp", G_APPLICATION_FLAGS_NONE);
    g_signal_connect(app, "activate", G_CALLBACK(activate), NULL);
    status = g_application_run(G_APPLICATION(app), argc, argv);
    g_object_unref(app);
    
    return status;
}
EOF

# Compile
gcc -o my-app main.c $(pkg-config --cflags --libs gtk4)
```

### Web Apps
```bash
# Create web app wrapper
cat > web-app.desktop << 'EOF'
[Desktop Entry]
Name=Web App
Exec=epiphany --app-mode=https://example.com
Icon=web-browser
Type=Application
Categories=Network;
EOF
```

## Installation Scripts

### Install Core Apps
```bash
#!/bin/bash
# install-core-apps.sh

CORE_APPS=(
    "calls"
    "chats"
    "gnome-contacts"
    "epiphany"
    "gnome-photos"
    "gnome-music"
    "gnome-maps"
    "gnome-calendar"
    "gnome-calculator"
    "gnome-clocks"
    "gnome-weather"
)

for app in "${CORE_APPS[@]}"; do
    echo "Installing $app..."
    sudo pacman -S "$app" --noconfirm
done
```

### Install Development Tools
```bash
#!/bin/bash
# install-dev-tools.sh

DEV_TOOLS=(
    "git"
    "gcc"
    "make"
    "pkg-config"
    "meson"
    "ninja"
    "gnome-builder"
    "vim"
    "code"
)

for tool in "${DEV_TOOLS[@]}"; do
    echo "Installing $tool..."
    sudo pacman -S "$tool" --noconfirm
done
```

## Configuration Files

### App Settings
```ini
# ~/.config/gtk-3.0/settings.ini
[Settings]
gtk-theme-name=Adwaita
gtk-icon-theme-name=Adwaita
gtk-font-name=Sans 10
gtk-cursor-theme-name=Adwaita
gtk-enable-animations=true
gtk-application-prefer-dark-theme=false
```

### Mobile Preferences
```json
# ~/.config/phosh/phosh.config
{
    "scale": 1.0,
    "rotation": "normal",
    "lockscreen": {
        "enabled": true,
        "timeout": 300
    },
    "notifications": {
        "enabled": true,
        "position": "top"
    }
}
```

## App Development Guidelines

### Mobile UI Design
- Use large touch targets (minimum 44x44px)
- Implement gesture support
- Optimize for small screens
- Use mobile-friendly layouts

### Performance Optimization
- Minimize resource usage
- Use efficient algorithms
- Implement lazy loading
- Optimize for battery life

### Accessibility
- Support screen readers
- Provide high contrast themes
- Implement keyboard navigation
- Use semantic markup

## Testing

### Device Testing
```bash
# Test on real device
adb push my-app /usr/local/bin/
adb shell chmod +x /usr/local/bin/my-app
adb shell my-app

# Test with QEMU
qemu-system-aarch64 -M virt -cpu cortex-a72 -m 2G \
  -hda archm.img -serial mon:stdio
```

### Automated Testing
```bash
# Create test suite
cat > test-app.sh << 'EOF'
#!/bin/bash

# Test app startup
timeout 10s my-app &
APP_PID=$!

# Check if running
if ps -p $APP_PID > /dev/null; then
    echo "App started successfully"
    kill $APP_PID
else
    echo "App failed to start"
    exit 1
fi
EOF

chmod +x test-app.sh
```

## Distribution

### Create Package
```bash
# Create PKGBUILD for custom app
cat > PKGBUILD << 'EOF'
pkgname=my-app
pkgver=1.0.0
pkgrel=1
pkgdesc="My mobile application"
arch=('any')
depends=('gtk4')
source=("$pkgname-$pkgver.tar.gz")
md5sums=('SKIP')

build() {
    cd "$pkgname-$pkgver"
    make
}

package() {
    cd "$pkgname-$pkgver"
    make DESTDIR="$pkgdir/" install
}
EOF

# Build package
makepkg -s
```

### App Store
- Submit to Flathub
- Create AUR package
- Distribute via GitHub Releases
- Provide installation scripts
