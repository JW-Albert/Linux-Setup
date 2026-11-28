#!/bin/bash
#For Debian based systems

set -e  # Exit script if there is an error

echo "[INFO] Installing curl"
sudo apt install curl -y

clear

echo "[INFO] Creating keyring directory /usr/share/keyrings"
sudo mkdir -p --mode=0755 /usr/share/keyrings

clear

echo "[INFO] Downloading Cloudflare GPG key"
curl -fsSL https://pkg.cloudflare.com/cloudflare-public-v2.gpg | sudo tee /usr/share/keyrings/cloudflare-public-v2.gpg >/dev/null

clear

echo "[INFO] Adding cloudflared apt repository"
echo 'deb [signed-by=/usr/share/keyrings/cloudflare-public-v2.gpg] https://pkg.cloudflare.com/cloudflared any main' | sudo tee /etc/apt/sources.list.d/cloudflared.list

clear

echo "[INFO] Updating apt"
sudo apt-get update

clear

echo "[INFO] Installing cloudflared"
sudo apt-get install cloudflared -y

clear

echo "[INFO] Cloudflare installation completed"
