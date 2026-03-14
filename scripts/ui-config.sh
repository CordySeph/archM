#!/bin/bash

# UI Configuration for ArchM Mobile

configure_wayland() {
    echo "Configuring Wayland..."
    
    # Create Wayland configuration directory
    mkdir -p /etc/xdg/wayland-sessions
    
    # Phosh session
    cat > /etc/xdg/wayland-sessions/phosh.desktop << 'EOF'
[Desktop Entry]
Name=Phosh
Comment=Phone Shell
Exec=phosh
Type=Application
DesktopNames=phosh;
EOF
    
    # Sway session (alternative)
    cat > /etc/xdg/wayland-sessions/sway.desktop << 'EOF'
[Desktop Entry]
Name=Sway
Comment=Sway Wayland compositor
Exec=sway
Type=Application
DesktopNames=sway;
EOF
}

configure_phosh() {
    echo "Configuring Phosh..."
    
    # Phosh configuration
    mkdir -p /etc/phosh
    
    cat > /etc/phosh/phoc.ini << 'EOF'
[core]
# Enable hotplugging
hotplug=true
# Enable Xwayland support
xwayland=true

[output]
# Default mode
mode=preferred
# Transform (normal, 90, 180, 270)
transform=normal
# Scale
scale=1

[view]
# Default workspace
workspace=0
# Maximize on startup
maximize=false

[keyboard]
# Repeat delay (ms)
repeat-delay=600
# Repeat rate (ms)
repeat-rate=25

[touch]
# Touch device calibration
calibration=

[libinput]
# Touch settings
touchpad-tap=true
touchpad-dwt=true
# Mouse settings
middle-emulation=false
natural-scroll=false

[screen-locker]
# Lock screen command
lock-command=phosh-lock-screen
EOF
}

configure_sway() {
    echo "Configuring Sway..."
    
    # Sway configuration
    mkdir -p /etc/sway/config.d
    
    cat > /etc/sway/config << 'EOF'
# Default config for sway
#
# Read `man 5 sway` for a complete reference.

$mod Mod4

# Font for window titles
font pango:monospace 8

# Drag floating windows
floating_modifier $mod

# Reload/restart
bindsym $mod+Shift+r reload
bindsym $mod+Shift+e exit

# Application launcher
bindsym $mod+d exec dmenu_run
bindsym $mod+Return exec alacritty

# Kill focused window
bindsym $mod+q kill

# Change focus
bindsym $mod+h focus left
bindsym $mod+j focus down
bindsym $mod+k focus up
bindsym $mod+l focus right

# Move focused window
bindsym $mod+Shift+h move left
bindsym $mod+Shift+j move down
bindsym $mod+Shift+k move up
bindsym $mod+Shift+l move right

# Split
bindsym $mod+h splith
bindsym $mod+v splitv

# Fullscreen
bindsym $mod+f fullscreen

# Layout
bindsym $mod+s layout stacking
bindsym $mod+w layout tabbed
bindsym $mod+e layout toggle split

# Floating
bindsym $mod+Shift+space floating toggle

# Workspaces
set $ws1 "1"
set $ws2 "2"
set $ws3 "3"
set $ws4 "4"
set $ws5 "5"
set $ws6 "6"
set $ws7 "7"
set $ws8 "8"
set $ws9 "9"
set $ws10 "10"

bindsym $mod+1 workspace $ws1
bindsym $mod+2 workspace $ws2
bindsym $mod+3 workspace $ws3
bindsym $mod+4 workspace $ws4
bindsym $mod+5 workspace $ws5
bindsym $mod+6 workspace $ws6
bindsym $mod+7 workspace $ws7
bindsym $mod+8 workspace $ws8
bindsym $mod+9 workspace $ws9
bindsym $mod+0 workspace $ws10

# Move container to workspace
bindsym $mod+Shift+1 move container to workspace $ws1
bindsym $mod+Shift+2 move container to workspace $ws2
bindsym $mod+Shift+3 move container to workspace $ws3
bindsym $mod+Shift+4 move container to workspace $ws4
bindsym $mod+Shift+5 move container to workspace $ws5
bindsym $mod+Shift+6 move container to workspace $ws6
bindsym $mod+Shift+7 move container to workspace $ws7
bindsym $mod+Shift+8 move container to workspace $ws8
bindmod+Shift+9 move container to workspace $ws9
bindsym $mod+Shift+0 move container to workspace $ws10

# Resize
mode "resize" {
    bindsym h resize shrink width 10 px or 10 ppt
    bindsym j resize grow height 10 px or 10 ppt
    bindsym k resize shrink height 10 px or 10 ppt
    bindsym l resize grow width 10 px or 10 ppt
    bindsym Return mode "default"
    bindsym Escape mode "default"
}
bindsym $mod+r mode "resize"

# Bar
bar {
    position top
    status_command while date +'%Y-%m-%d %I:%M:%S %p'; do sleep 1; done
}

# Input configuration
input "type:touchpad" {
    tap enabled
    natural_scroll enabled
}

input "type:keyboard" {
    repeat_delay 600
    repeat_rate 25
}

# Output configuration
output * {
    bg #000000 solid_color
}

# Rules
for_window [floating] border normal
for_window [app_id="^floating$"] floating enable
for_window [class="^floating$"] floating enable

# Startup applications
exec_always {
    # Network applet
    nm-applet --indicator
    # Bluetooth applet
    blueman-applet
    # Power management
    upowerd
}
EOF
}

configure_gtk() {
    echo "Configuring GTK settings..."
    
    # GTK3 settings
    mkdir -p /etc/gtk-3.0
    cat > /etc/gtk-3.0/settings.ini << 'EOF'
[Settings]
# Theme
gtk-theme-name=Adwaita
# Icon theme
gtk-icon-theme-name=Adwaita
# Font
gtk-font-name=Sans 10
# Cursor theme
gtk-cursor-theme-name=Adwaita
# Enable animations
gtk-enable-animations=true
# Primary button
gtk-primary-button-warps-slider=false
# Application prefer dark theme
gtk-application-prefer-dark-theme=false
EOF
    
    # GTK4 settings
    mkdir -p /etc/gtk-4.0
    cp /etc/gtk-3.0/settings.ini /etc/gtk-4.0/settings.ini
}

configure_touch() {
    echo "Configuring touch input..."
    
    # Touch configuration
    mkdir -p /etc/libinput
    
    cat > /etc/libinput/local-overrides.quirks << 'EOF'
[Mobile Touchscreen]
MatchName=*
MatchUdevType=touchscreen
ModelMobileTouchscreen=1
AttrTouchRotation=none
EOF
    
    # Touchegg for touch gestures
    cat > /etc/touchegg/touchegg.conf << 'EOF'
<touchegg>
    <settings>
        <property name="composed_gestures">true</property>
        <property name="execute_by_system">true</property>
    </settings>
    
    <application name="All">
        <gesture type="SWIPE" fingers="3" direction="UP">
            <action type="RUN_COMMAND">
                <command>swaymsg workspace prev</command>
            </action>
        </gesture>
        
        <gesture type="SWIPE" fingers="3" direction="DOWN">
            <action type="RUN_COMMAND">
                <command>swaymsg workspace next</command>
            </action>
        </gesture>
        
        <gesture type="SWIPE" fingers="2" direction="LEFT">
            <action type="RUN_COMMAND">
                <command>swaymsg focus left</command>
            </action>
        </gesture>
        
        <gesture type="SWIPE" fingers="2" direction="RIGHT">
            <action type="RUN_COMMAND">
                <command>swaymsg focus right</command>
            </action>
        </gesture>
        
        <gesture type="PINCH" fingers="2" direction="IN">
            <action type="RUN_COMMAND">
                <command>swaymsg fullscreen toggle</command>
            </action>
        </gesture>
    </application>
</touchegg>
EOF
}

setup_mobile_apps() {
    echo "Setting up mobile applications..."
    
    # Create mobile app categories
    mkdir -p /usr/share/desktop-directories
    
    cat > /usr/share/desktop-directories/phone.directory << 'EOF'
[Desktop Entry]
Name=Phone
Comment=Phone applications
Icon=phone
Type=Directory
EOF
    
    cat > /usr/share/desktop-directories/mobile.directory << 'EOF'
[Desktop Entry]
Name=Mobile
Comment=Mobile applications
Icon=smartphone
Type=Directory
EOF
}

configure_display() {
    echo "Configuring display settings..."
    
    # Display configuration for mobile screens
    cat > /etc/X11/xorg.conf.d/99-mobile-display.conf << 'EOF'
Section "Device"
    Identifier "Mobile GPU"
    Driver "modesetting"
    Option "AccelMethod" "glamor"
    Option "TearFree" "true"
EndSection

Section "Screen"
    Identifier "Mobile Screen"
    Device "Mobile GPU"
    Option "Rotate" "normal"
    Option "DPI" "160 x 160"
EndSection

Section "InputClass"
    Identifier "Touchscreen"
    MatchIsTouchscreen "on"
    Option "EmulateThirdButton" "false"
    Option "EmulateTwoFingerMouse" "false"
    Option "TransformationMatrix" "1 0 0 0 1 0 0 0 1"
EndSection
EOF
}

main() {
    configure_wayland
    configure_phosh
    configure_sway
    configure_gtk
    configure_touch
    setup_mobile_apps
    configure_display
    echo "UI configuration completed"
}

main "$@"
