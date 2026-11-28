#!/bin/bash

set -e

clear

echo "[INFO] Updating apt"
sudo apt update

clear

echo "[INFO] Installing gcc and g++"
sudo apt install gcc g++ -y

clear

echo "[Done] GCC and G++ are installed."
