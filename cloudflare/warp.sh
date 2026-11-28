#!/bin/bash

set -e  # Exit script if there is an error

clear

echo "[INFO] Adding Cloudflare WARP GPG key"
curl -fsSL https://pkg.cloudflareclient.com/pubkey.gpg | sudo gpg --yes --dearmor --output /usr/share/keyrings/cloudflare-warp-archive-keyring.gpg

echo "[INFO] Adding Cloudflare WARP apt repository"
echo "deb [signed-by=/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg] https://pkg.cloudflareclient.com/ $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/cloudflare-client.list

echo "[INFO] Updating apt"
sudo apt-get update

echo "[INFO] Installing cloudflare-warp"
sudo apt-get install cloudflare-warp

echo "[INFO] Cloudflare WARP installation completed"
