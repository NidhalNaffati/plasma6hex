#!/bin/bash

# Flatpak Apps Installation Script
# This script installs the listed flatpak applications

set +e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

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

print_status "Starting Flatpak apps installation..."

APPS=(
    "com.github.IsmaelMartinez.teams_for_linux"
    "com.obsproject.Studio"
    "com.stremio.Stremio"
    "io.beekeeperstudio.Studio"
    "io.github.aandrew_me.ytdn"
    "org.filezillaproject.Filezilla"
    "org.mozilla.thunderbird"
    "org.onlyoffice.desktopeditors"
    "org.videolan.VLC"
)

for APP in "${APPS[@]}"; do
    print_status "Installing $APP..."
    if flatpak install --assumeyes flathub "$APP"; then
        print_success "$APP installed"
    else
        print_error "Failed to install $APP"
    fi
done

print_success "All Flatpak apps installation completed!"
