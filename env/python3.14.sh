#!/bin/bash
set -e
clear

# Install build dependencies
echo "[INFO] Installing build dependencies"
sudo apt update
sudo apt install -y build-essential libssl-dev zlib1g-dev \
  libncurses5-dev libgdbm-dev libnss3-dev \
  libreadline-dev libffi-dev libsqlite3-dev \
  wget libbz2-dev liblzma-dev

clear

# Download source code
echo "[INFO] Downloading Python 3.14.10 source"
wget https://www.python.org/ftp/python/3.14.10/Python-3.14.10.tar.xz

clear

# Verify SHA-256
echo "[INFO] Verifying SHA-256 checksum"
echo "de414a57119abef52784d8993e341d53aed635fc2b05c2607d9f98a2c5b72032  Python-3.14.10.tar.xz" | sha256sum -c -

clear

# Extract
echo "[INFO] Extracting Python-3.14.10.tar.xz"
tar -xf Python-3.14.10.tar.xz
cd Python-3.14.10

clear

# Build and install
echo "[INFO] Configuring build"
./configure --enable-optimizations
echo "[INFO] Compiling (this may take a few minutes)"
make -j$(nproc)
echo "[INFO] Installing Python 3.14.10"
sudo make altinstall

clear

echo "Done"
echo "[INFO] Installed version:"
python3.14 --version
