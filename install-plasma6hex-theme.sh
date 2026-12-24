#!/bin/bash

# Plasma6Hex Light Theme Configuration Script
# This script automates the installation and configuration of the plasma6hex theme

# Don't exit on non-critical errors, but still catch major failures
set +e  # Allow script to continue on some errors

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored messages
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if file exists
check_file() {
    if [ ! -f "$1" ]; then
        print_error "File not found: $1"
        print_warning "Please ensure all theme files are in the current directory: $(pwd)"
        return 1
    fi
    return 0
}

# Function to create directory if it doesn't exist
create_dir() {
    if [ ! -d "$1" ]; then
        mkdir -p "$1"
        print_status "Created directory: $1"
    fi
}

print_status "Starting Plasma6Hex Light Theme Configuration..."

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.local/share/plasma6hex-backups/$(date +%Y%m%d-%H%M%S)"

copy_failed() {
    print_error "Copy failed, stopping. Any backup made is in $BACKUP_DIR"
    if ! pgrep -u "$(id -u)" -x plasmashell > /dev/null; then
        nohup plasmashell > /dev/null 2>&1 &
    fi
    exit 1
}

# Save every existing file that the given source directory would overwrite
# Usage: backup_existing <source dir> <target dir> <name inside the backup>
backup_existing() {
    local rel
    while IFS= read -r -d '' rel; do
        if [ -e "$2/$rel" ]; then
            mkdir -p "$BACKUP_DIR/$3/$(dirname "$rel")" &&
                cp -a "$2/$rel" "$BACKUP_DIR/$3/$rel" || return 1
        fi
    done < <(cd "$1" && find . -type f -printf '%P\0')
}

# Step 1: Install required packages
print_status "Installing required packages..."
if ! sudo dnf install -y qt5-qttools kate curl wget rsync git dconf sassc dconf-editor gnome-weather gnome-clocks; then
    print_error "Failed to install required packages"
    exit 1
fi
print_success "Required packages installed"

# Back up the settings this script replaces
print_status "Backing up current settings to $BACKUP_DIR..."
if ! { backup_existing "$SCRIPT_DIR/plasma-config" "$HOME" home &&
       backup_existing "$SCRIPT_DIR/kvantum-config" "$HOME/.config/Kvantum" home/.config/Kvantum &&
       backup_existing "$SCRIPT_DIR/konsole/profiles" "$HOME/.local/share/konsole" home/.local/share/konsole &&
       backup_existing "$SCRIPT_DIR/konsole/colorschemes" "$HOME/.local/share/konsole" home/.local/share/konsole &&
       mkdir -p "$BACKUP_DIR/home/.config" &&
       { [ ! -f "$HOME/.config/konsolerc" ] || cp -a "$HOME/.config/konsolerc" "$BACKUP_DIR/home/.config/"; } &&
       dconf dump / > "$BACKUP_DIR/dconf-settings.ini"; }; then
    print_error "Backup failed, nothing has been changed"
    exit 1
fi
print_success "Backup created"

# Step 2: Install Plasma Theme
print_status "Installing Plasma theme..."
if [ -d "$SCRIPT_DIR/plasma-theme" ]; then
    create_dir "$HOME/.local/share"
    cp -r "$SCRIPT_DIR/plasma-theme/"* "$HOME/.local/share/" || copy_failed
    print_success "Plasma theme installed"
else
    print_error "plasma-theme directory not found"
    exit 1
fi

# Step 3: Install GTK Theme
print_status "Installing GTK theme..."
if [ -d "$SCRIPT_DIR/gtk-theme" ]; then
    create_dir "$HOME/.themes"
    cp -r "$SCRIPT_DIR/gtk-theme/"* "$HOME/.themes/" || copy_failed
    print_success "GTK theme installed"
else
    print_error "gtk-theme directory not found"
    exit 1
fi

# Step 4: Install Kvantum Configuration
print_status "Installing Kvantum configuration..."
if [ -d "$SCRIPT_DIR/kvantum-config" ]; then
    create_dir "$HOME/.config/Kvantum"
    cp -r "$SCRIPT_DIR/kvantum-config/"* "$HOME/.config/Kvantum/" || copy_failed
    print_success "Kvantum configuration installed"
else
    print_error "kvantum-config directory not found"
    exit 1
fi

# Step 5: Install Icons
print_status "Installing icons..."
if [ -d "$SCRIPT_DIR/icons" ]; then
    create_dir "$HOME/.local/share/icons"
    cp -r "$SCRIPT_DIR/icons/"* "$HOME/.local/share/icons/" || copy_failed
    print_success "Icons installed"
else
    print_error "icons directory not found"
    exit 1
fi

# Step 6: Install Cursors
print_status "Installing cursors..."
if [ -d "$SCRIPT_DIR/cursors" ]; then
    create_dir "$HOME/.icons"
    cp -r "$SCRIPT_DIR/cursors/"* "$HOME/.icons/" || copy_failed
    print_success "Cursors installed"
else
    print_error "cursors directory not found"
    exit 1
fi

# Step 7: Install Fonts
print_status "Installing fonts..."
if [ -d "$SCRIPT_DIR/fonts" ]; then
    create_dir "$HOME/.local/share/fonts"
    cp -r "$SCRIPT_DIR/fonts/"* "$HOME/.local/share/fonts/" || copy_failed
    print_success "Fonts installed"
    fc-cache -f "$HOME/.local/share/fonts" 2>/dev/null || true
else
    print_error "fonts directory not found"
    exit 1
fi

# Step 8: Install Wallpapers
print_status "Installing wallpapers..."
if [ -d "$SCRIPT_DIR/wallpapers" ]; then
    create_dir "$HOME/.local/share/wallpapers"
    cp -r "$SCRIPT_DIR/wallpapers/"* "$HOME/.local/share/wallpapers/" || copy_failed
    print_success "Wallpapers installed"
else
    print_error "wallpapers directory not found"
    exit 1
fi

# Step 9: Install Plasmoids
print_status "Installing plasmoids..."
if [ -d "$SCRIPT_DIR/plasmoids" ]; then
    create_dir "$HOME/.local/share/plasma/plasmoids"
    cp -r "$SCRIPT_DIR/plasmoids/"* "$HOME/.local/share/plasma/plasmoids/" || copy_failed
    print_success "Plasmoids installed"
else
    print_error "plasmoids directory not found"
    exit 1
fi

# Step 10: Install SDDM Theme (requires sudo)
print_status "Installing SDDM theme..."
if ! command -v sddm > /dev/null; then
    print_status "SDDM is not installed (Fedora now uses Plasma Login Manager), skipping..."
elif [ -d "$SCRIPT_DIR/sddm" ]; then
    sudo cp -r "$SCRIPT_DIR/sddm/"* /
    if [ -d "/usr/share/sddm/themes/hexabee-light" ]; then
        print_success "SDDM theme directory confirmed: /usr/share/sddm/themes/hexabee-light"
    fi
else
    print_warning "sddm directory not found, skipping..."
fi

# Step 11: Apply Plasma Configuration
print_status "Stopping plasmashell..."
timeout 10 kquitapp6 plasmashell || {
    print_warning "kquitapp6 timed out or failed, trying killall..."
    killall plasmashell 2>/dev/null || print_warning "No plasmashell process found"
}

sleep 2

print_status "Applying Plasma configuration..."
if [ -d "$SCRIPT_DIR/plasma-config" ]; then
    # Also catches a dangling symlink, which would make the copy below fail
    if [ -e "$HOME/.config/gtk-4.0/assets" ] || [ -L "$HOME/.config/gtk-4.0/assets" ]; then
        print_status "Removing existing GTK-4.0 assets directory..."
        rm -rf "$HOME/.config/gtk-4.0/assets"
    fi

    cp -r "$SCRIPT_DIR/plasma-config/.config/"* "$HOME/.config/" || copy_failed
    cp "$SCRIPT_DIR/plasma-config/.gtkrc-2.0" "$HOME/" 2>/dev/null || true

    print_success "Plasma configuration applied"
else
    print_error "plasma-config directory not found"
    exit 1
fi

# Step 12: Apply GNOME/dconf Settings
print_status "Applying GNOME settings..."
if [ -f "$SCRIPT_DIR/plasma6hex-gnome-setting.dconf" ]; then
    dconf load / < "$SCRIPT_DIR/plasma6hex-gnome-setting.dconf" || {
        print_warning "dconf load had issues, but continuing..."
    }
    print_success "GNOME settings applied"
else
    print_warning "GNOME dconf file not found, skipping..."
fi

# Step 13: Install Konsole Configuration
print_status "Installing Konsole configuration..."
if [ -d "$SCRIPT_DIR/konsole" ]; then
    if [ -f "$SCRIPT_DIR/konsole/konsolerc" ]; then
        cp "$SCRIPT_DIR/konsole/konsolerc" "$HOME/.config/konsolerc"
    fi
    if [ -d "$SCRIPT_DIR/konsole/profiles" ]; then
        create_dir "$HOME/.local/share/konsole"
        cp -r "$SCRIPT_DIR/konsole/profiles/"* "$HOME/.local/share/konsole/" || copy_failed
    fi
    if [ -d "$SCRIPT_DIR/konsole/colorschemes" ]; then
        create_dir "$HOME/.local/share/konsole"
        cp -r "$SCRIPT_DIR/konsole/colorschemes/"* "$HOME/.local/share/konsole/" || copy_failed
    fi
    print_success "Konsole configuration installed"
else
    print_warning "konsole directory not found, skipping..."
fi

# Step 14: Restart plasmashell
print_status "Restarting plasmashell..."
nohup plasmashell > /dev/null 2>&1 &
sleep 3

print_success "Plasma6Hex Light Theme configuration completed successfully!"
print_status "The theme should now be active. You may need to:"
print_status "1. Log out and log back in for all changes to take effect"
print_status "2. If you use SDDM, select the new theme in System Settings"
print_status "3. Restart your system if needed"

print_status "Your previous settings are in $BACKUP_DIR"

echo -e "${GREEN}Configuration complete!${NC}"
