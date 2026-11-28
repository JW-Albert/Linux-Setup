#!/bin/bash

set -e  # Exit script if there is an error

clear

echo "[INFO] Updating apt"
sudo apt update && sudo apt upgrade -y

echo "[INFO] Installing wget"
sudo apt install -y wget

echo "[INFO] Installing Docker (includes Docker Compose plugin)"
wget -qO- https://get.docker.com | sudo bash

echo "[INFO] Setting Docker to start automatically on boot"
sudo systemctl enable docker

echo "[INFO] Docker version"
sudo docker -v

echo "[INFO] Docker Compose version"
sudo docker compose version
