#!/bin/bash

# System Packages Installation Script
# This script installs common system packages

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

print_status "Starting system packages installation..."

PACKAGES=(
    git
    curl
    wget
    zsh
    htop
    unzip
    zip
    tree
    tmux
    vim
    nano
    lm_sensors
)

if ! sudo dnf install -y "${PACKAGES[@]}"; then
    print_error "Failed to install some packages"
    exit 1
fi

print_success "System packages installed successfully!"
