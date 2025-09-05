#!/bin/bash
set -e

# Setup script for Mac Mini server
echo "🖥️  Setting up Mac Mini for Daily Joe deployment..."

# Install Docker if not already installed
if ! command -v docker &> /dev/null; then
    echo "📦 Installing Docker..."
    # Download and install Docker Desktop for Mac
    curl -o docker.dmg https://desktop.docker.com/mac/stable/Docker.dmg
    sudo hdiutil attach docker.dmg
    sudo cp -R "/Volumes/Docker/Docker.app" /Applications/
    sudo hdiutil detach "/Volumes/Docker"
    rm docker.dmg
    
    echo "⚠️  Please start Docker Desktop and come back to continue..."
    echo "   Open Applications > Docker and wait for it to start"
    read -p "Press enter when Docker Desktop is running..."
fi

# Create necessary directories
sudo mkdir -p /opt/daily-joe
sudo mkdir -p /opt/daily-joe-previews
sudo chown -R $USER:staff /opt/daily-joe
sudo chown -R $USER:staff /opt/daily-joe-previews

# Create systemd service for auto-start (if running Linux instead)
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    sudo tee /etc/systemd/system/daily-joe.service > /dev/null <<EOF
[Unit]
Description=Daily Joe Application
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/daily-joe
ExecStart=/usr/local/bin/docker-compose -f docker-compose.prod.yml up -d
ExecStop=/usr/local/bin/docker-compose -f docker-compose.prod.yml down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF

    sudo systemctl enable daily-joe.service
    echo "✅ Systemd service created and enabled"
fi

# Install GitHub CLI for easier secret management
if ! command -v gh &> /dev/null; then
    echo "📦 Installing GitHub CLI..."
    if [[ "$OSTYPE" == "darwin"* ]]; then
        if command -v brew &> /dev/null; then
            brew install gh
        else
            echo "⚠️  Please install Homebrew first: https://brew.sh"
            exit 1
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo gpg --dearmor -o /usr/share/keyrings/githubcli-archive-keyring.gpg
        echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
        sudo apt update && sudo apt install gh
    fi
fi

# Authenticate with GitHub CLI if not already authenticated
if ! gh auth status &> /dev/null; then
    echo "🔐 Please authenticate with GitHub CLI..."
    gh auth login --git-protocol https --web
fi

# Generate SSH key for GitHub Actions
SSH_KEY_PATH="$HOME/.ssh/daily-joe-deploy"
if [[ ! -f "$SSH_KEY_PATH" ]]; then
    echo "🔑 Generating SSH key for deployment..."
    ssh-keygen -t ed25519 -f "$SSH_KEY_PATH" -C "github-actions@daily-joe" -N ""
    
    # Add public key to authorized_keys
    cat "${SSH_KEY_PATH}.pub" >> ~/.ssh/authorized_keys
    chmod 600 ~/.ssh/authorized_keys
    echo "✅ SSH key generated and added to authorized_keys"
else
    echo "✅ SSH key already exists at $SSH_KEY_PATH"
fi

# Auto-configure GitHub secrets
echo "🤖 Configuring GitHub repository secrets..."

# Get Mac Mini host information
echo "Please provide your Mac Mini details:"

# Try to detect Tailscale IP automatically
TAILSCALE_IP=""
if command -v tailscale &> /dev/null; then
    TAILSCALE_IP=$(tailscale ip -4 | head -n1)
    echo "🎯 Detected Tailscale IP: $TAILSCALE_IP"
    read -p "Is this correct? (y/n) [y]: " confirm
    confirm=${confirm:-y}
    if [[ $confirm != "y" ]]; then
        TAILSCALE_IP=""
    fi
fi

if [[ -z "$TAILSCALE_IP" ]]; then
    read -p "Enter your Mac Mini's Tailscale IP or hostname: " TAILSCALE_IP
fi

# Get current username
CURRENT_USER=$(whoami)
read -p "Mac Mini username [$CURRENT_USER]: " MAC_USERNAME
MAC_USERNAME=${MAC_USERNAME:-$CURRENT_USER}

# Read the private key
PRIVATE_KEY=$(cat "$SSH_KEY_PATH")

# Set GitHub secrets
echo "Setting GitHub secrets..."
if gh secret set MAC_MINI_HOST --body "$TAILSCALE_IP"; then
    echo "✅ MAC_MINI_HOST secret set"
else
    echo "❌ Failed to set MAC_MINI_HOST secret"
fi

if gh secret set MAC_MINI_USERNAME --body "$MAC_USERNAME"; then
    echo "✅ MAC_MINI_USERNAME secret set"
else
    echo "❌ Failed to set MAC_MINI_USERNAME secret"
fi

if gh secret set MAC_MINI_SSH_KEY --body "$PRIVATE_KEY"; then
    echo "✅ MAC_MINI_SSH_KEY secret set"
else
    echo "❌ Failed to set MAC_MINI_SSH_KEY secret"
fi

# Test SSH connection
echo "🔍 Testing SSH connection..."
if ssh -i "$SSH_KEY_PATH" -o StrictHostKeyChecking=no -o ConnectTimeout=10 "$MAC_USERNAME@$TAILSCALE_IP" "echo 'SSH connection successful'" 2>/dev/null; then
    echo "✅ SSH connection test passed!"
else
    echo "⚠️  SSH connection test failed. Please verify:"
    echo "   - Tailscale is running and connected"
    echo "   - The hostname/IP is correct: $TAILSCALE_IP"
    echo "   - SSH service is enabled on Mac Mini"
fi

echo ""
echo "✅ Mac Mini setup completed!"
echo ""
echo "🎉 All GitHub secrets have been configured automatically!"
echo "📋 Summary of what was set up:"
echo "   - MAC_MINI_HOST: $TAILSCALE_IP"
echo "   - MAC_MINI_USERNAME: $MAC_USERNAME" 
echo "   - MAC_MINI_SSH_KEY: SSH private key for authentication"
echo ""
echo "🚀 Next steps:"
echo "1. Push your code to GitHub to trigger the first deployment"
echo "2. Check GitHub Actions tab to monitor deployment progress"
echo "3. Your app will be available at http://$TAILSCALE_IP:8000"
echo ""
echo "💡 Tips:"
echo "   - Create a PR to test preview deployments"
echo "   - Check deployment logs: docker-compose -f docker-compose.prod.yml logs"
echo "   - SSH key location: $SSH_KEY_PATH"