#!/bin/bash

set -e  # Exit script if there is an error

clear

echo "[INFO] Updating apt"
sudo apt update

clear

echo "[INFO] Installing wget"
sudo apt install -y wget

clear

echo "[INFO] Installing Docker (includes Docker Compose plugin)"
wget -qO- https://get.docker.com | sudo bash

clear

echo "[INFO] Setting Docker to start automatically on boot"
sudo systemctl enable docker

clear

echo "[INFO] Add user into docker group"
sudo usermod -aG docker "$USER"

clear

echo "[INFO] Docker version"
sudo docker -v

echo "[INFO] Docker Compose version"
sudo docker compose version
