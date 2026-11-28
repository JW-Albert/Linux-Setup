#!/bin/bash

set -e  # Exit script if there is an error

clear

# === Basic Settings ===
echo "[SETUP] Backing up sshd_config..."
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak.$(date +%s)

# === 1. Read SSH Port ===
read -p "[INPUT] Please enter SSH Port (default: 22): " ssh_port
ssh_port=${ssh_port:-22}
echo "[INFO] Setting SSH Port to $ssh_port"

# Modify SSH Port
sudo sed -i '/^#\?Port /d' /etc/ssh/sshd_config
echo "Port $ssh_port" | sudo tee -a /etc/ssh/sshd_config

# === 2. Allow root login? ===
read -p "[INPUT] Allow root SSH login? (yes/no, default: no): " allow_root
allow_root=${allow_root:-no}
echo "[INFO] Setting PermitRootLogin to $allow_root"

# Modify root login settings
sudo sed -i '/^#\?PermitRootLogin /d' /etc/ssh/sshd_config
echo "PermitRootLogin $allow_root" | sudo tee -a /etc/ssh/sshd_config

# === 3. Enable port 80 and 443? ===
read -p "[INPUT] Open port 80? (y/N): " open_80
read -p "[INPUT] Open port 443? (y/N): " open_443
read -p "[INPUT] Drop ICMP (block ping)? (y/N): " drop_icmp

# === 4. Restart SSH ===
echo "[INFO] Restarting SSH service..."
sudo systemctl restart ssh

# === 5. Install and configure ufw firewall ===
echo "[INFO] Installing ufw (Uncomplicated Firewall)..."
# sudo apt update -y
sudo apt install ufw -y

echo "[INFO] Setting default firewall rules: deny all incoming, allow all outgoing"
sudo ufw default deny incoming
sudo ufw default allow outgoing

echo "[INFO] Opening TCP port $ssh_port"
sudo ufw allow "$ssh_port"/tcp

if [[ $open_80 =~ ^[yY]$ ]]; then
  echo "[INFO] Opening TCP port 80"
  sudo ufw allow 80/tcp
fi

if [[ $open_443 =~ ^[yY]$ ]]; then
  echo "[INFO] Opening TCP port 443"
  sudo ufw allow 443/tcp
fi

echo "[INFO] Enabling ufw firewall..."
sudo ufw --force enable

# === 6. Modify ICMP DROP (optional) ===
if [[ $drop_icmp =~ ^[yY]$ ]]; then
  echo "[INFO] Backing up before.rules..."
  sudo cp /etc/ufw/before.rules /etc/ufw/before.rules.bak.$(date +%s)

  echo "[INFO] Modifying ICMP rules to DROP..."
  sudo sed -i '/-A ufw-before-input -p icmp --icmp-type destination-unreachable/s/ACCEPT/DROP/' /etc/ufw/before.rules
  sudo sed -i '/-A ufw-before-input -p icmp --icmp-type time-exceeded/s/ACCEPT/DROP/' /etc/ufw/before.rules
  sudo sed -i '/-A ufw-before-input -p icmp --icmp-type parameter-problem/s/ACCEPT/DROP/' /etc/ufw/before.rules
  sudo sed -i '/-A ufw-before-input -p icmp --icmp-type echo-request/s/ACCEPT/DROP/' /etc/ufw/before.rules

  echo "[INFO] Reloading ufw firewall rules..."
  sudo ufw reload
else
  echo "[INFO] Keeping default ICMP rules (ping allowed)"
fi

# === Completion prompt ===
echo
echo "[DONE] All settings completed!"
echo "[INFO] Please use SSH port $ssh_port to login to the system."