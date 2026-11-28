#!/bin/bash
# Installs uv (Python package and project manager) for the current user.
# Do NOT run with sudo; uv is installed to ~/.local/bin.

set -e  # Exit script if there is an error

clear

if [ "$EUID" -eq 0 ]; then
    echo "[WARN] Running as root: uv will be installed for root only."
fi

echo "[INFO] Updating apt"
sudo apt update

clear

echo "[INFO] Installing curl"
sudo apt install curl -y

clear

echo "[INFO] Installing uv via official installer"
curl -LsSf https://astral.sh/uv/install.sh | sh

echo "[INFO] Loading uv into current shell"
export PATH="$HOME/.local/bin:$PATH"

clear

echo "[INFO] uv version"
uv --version

echo "[DONE] uv installed. Open a new shell (or run: source ~/.local/bin/env) to use uv."
