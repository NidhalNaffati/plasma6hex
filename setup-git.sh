#!/bin/bash

# Git Setup Script
# Installs git, configures identity, sets up SSH key, and useful defaults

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

print_status "Starting Git setup..."

# ------------------------------------------------------------------
# Step 1: Install git
# ------------------------------------------------------------------
print_status "Installing git..."
if ! command -v git &>/dev/null; then
    sudo dnf install -y git
fi
print_success "Git is installed: $(git --version)"

# ------------------------------------------------------------------
# Step 2: Configure git identity
# ------------------------------------------------------------------
print_status "Configuring git identity..."
git config --global user.name "Nidhal Naffati"
git config --global user.email "nidhalnaffati@gmail.com"
print_success "Git identity configured: Nidhal Naffati <nidhalnaffati@gmail.com>"

# ------------------------------------------------------------------
# Step 3: Useful git defaults
# ------------------------------------------------------------------
print_status "Setting git defaults..."
git config --global init.defaultBranch main
git config --global pull.rebase false
git config --global fetch.prune true
git config --global diff.colorMoved zebra
git config --global core.pager "less -FRX"

# VS Code as diff and merge tool
git config --global diff.tool vscode
git config --global difftool.vscode.cmd 'code --wait --diff $LOCAL $REMOTE'
git config --global merge.tool vscode
git config --global mergetool.vscode.cmd 'code --wait $MERGED'
git config --global mergetool.prompt false

print_success "Git defaults applied"

# ------------------------------------------------------------------
# Step 4: Git aliases
# ------------------------------------------------------------------
print_status "Setting git aliases..."
git config --global alias.st status
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.cm "commit -m"
git config --global alias.undo "reset --soft HEAD~1"
git config --global alias.last "log -1 HEAD"
git config --global alias.lg "log --oneline --graph --decorate --all"
git config --global alias.unstage "reset HEAD --"

print_success "Git aliases set"

# ------------------------------------------------------------------
# Step 5: Generate SSH key
# ------------------------------------------------------------------
SSH_KEY="$HOME/.ssh/id_ed25519"
if [ -f "$SSH_KEY" ]; then
    print_warning "SSH key already exists at $SSH_KEY"
else
    print_status "Generating SSH key (ed25519)..."
    mkdir -p "$HOME/.ssh"
    ssh-keygen -t ed25519 -C "nidhalnaffati@gmail.com" -f "$SSH_KEY" -N ""
    print_success "SSH key generated at $SSH_KEY"
fi

# ------------------------------------------------------------------
# Step 6: Display public key
# ------------------------------------------------------------------
if [ -f "$SSH_KEY.pub" ]; then
    echo ""
    echo -e "${YELLOW}========================================${NC}"
    echo -e "${YELLOW}   Your SSH Public Key${NC}"
    echo -e "${YELLOW}========================================${NC}"
    cat "$SSH_KEY.pub"
    echo -e "${YELLOW}========================================${NC}"
    echo ""
    print_status "Add this key to GitHub: https://github.com/settings/ssh/new"
fi

print_success "Git setup complete!"
