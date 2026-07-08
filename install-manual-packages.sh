#!/bin/bash

# Manually Installed Packages Restore Script
# Installs all packages you previously installed manually
# (excludes Fedora base system dependencies)

set +e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

print_status "Starting manual packages installation..."

# ------------------------------------------------------------------
# Step 1: Enable RPM Fusion (needed for nvidia, vlc, ffmpeg, etc.)
# ------------------------------------------------------------------
print_status "Enabling RPM Fusion repositories..."
sudo dnf install -y \
  "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
  "https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"

# ------------------------------------------------------------------
# Step 2: Add Docker CE repository
# ------------------------------------------------------------------
print_status "Adding Docker CE repository..."
sudo dnf install -y dnf-plugins-core
sudo dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo

# ------------------------------------------------------------------
# Step 3: Add Google Cloud CLI repository
# ------------------------------------------------------------------
print_status "Adding Google Cloud CLI repository..."
sudo tee /etc/yum.repos.d/google-cloud-cli.repo > /dev/null <<EOF
[google-cloud-cli]
name=Google Cloud CLI
baseurl=https://packages.cloud.google.com/yum/repos/cloud-sdk-el9-x86_64
enabled=1
gpgcheck=1
repo_gpgcheck=0
gpgkey=https://packages.cloud.google.com/yum/doc/rpm-package-key.gpg
EOF

# ------------------------------------------------------------------
# Step 4: Add HashiCorp repository (terraform)
# ------------------------------------------------------------------
print_status "Adding HashiCorp repository..."
sudo dnf config-manager addrepo --from-repofile=https://rpm.releases.hashicorp.com/fedora/hashicorp.repo

# ------------------------------------------------------------------
# Step 5: Install VS Code (Microsoft repo)
# ------------------------------------------------------------------
print_status "Installing VS Code..."
sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
sudo tee /etc/yum.repos.d/vscode.repo > /dev/null <<EOF
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF

# ------------------------------------------------------------------
# Step 6: Install Google Chrome
# ------------------------------------------------------------------
print_status "Installing Google Chrome..."
sudo dnf install -y fedora-workstation-repositories
sudo dnf config-manager setopt google-chrome.enabled=1

# ------------------------------------------------------------------
# Step 7: Install all manually installed packages
# ------------------------------------------------------------------
print_status "Installing packages..."

FEDORA_PACKAGES=(
  # Shell / CLI tools
  bat
  htop
  jq
  ripgrep
  tree
  zsh
  unzip
  zip
  nano
  git
  curl
  wget
  lm_sensors

  # Apps
  google-chrome-stable
  code

  # NVIDIA (via RPM Fusion)
  akmod-nvidia
  xorg-x11-drv-nvidia
  xorg-x11-drv-nvidia-cuda
  xorg-x11-drv-nvidia-libs
  xorg-x11-drv-nvidia-power
  nvidia-settings
  intel-media-driver
  gstreamer1-plugins-bad-freeworld
)

DOCKER_PACKAGES=(
  docker-ce
  docker-ce-cli
  containerd.io
  docker-buildx-plugin
  docker-compose-plugin
  docker-ce-rootless-extras
)

GOOGLE_CLOUD_PACKAGES=(
  google-cloud-cli
)

HASHICORP_PACKAGES=(
  terraform
)

sudo dnf install -y "${FEDORA_PACKAGES[@]}" || print_warning "Some Fedora packages failed"

sudo dnf install -y "${DOCKER_PACKAGES[@]}" || print_warning "Some Docker packages failed"

sudo dnf install -y "${GOOGLE_CLOUD_PACKAGES[@]}" || print_warning "Some Google Cloud packages failed"

sudo dnf install -y "${HASHICORP_PACKAGES[@]}" || print_warning "Some HashiCorp packages failed"

# ------------------------------------------------------------------
# Step 8: Enable Docker service
# ------------------------------------------------------------------
print_status "Enabling Docker service..."
sudo systemctl enable --now docker 2>/dev/null || print_warning "Docker service enable failed"

print_success "All manually installed packages have been installed!"
print_status "You may want to reboot or restart your session for NVIDIA drivers to take effect."
