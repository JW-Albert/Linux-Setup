#!/bin/bash

set -e  # Exit script if there is an error

clear || true

SSH_DIR="$HOME/.ssh"
AUTH_KEYS="$SSH_DIR/authorized_keys"

echo "[INFO] Generating SSH key for user: $(whoami) (home: $HOME)"

# === 1. Prepare ~/.ssh ===
echo "[INFO] Preparing $SSH_DIR..."
mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

# === 2. Select key type ===
echo "[INPUT] Select key type:"
echo "  1) ed25519 (recommended)"
echo "  2) rsa 4096"
echo "  3) ecdsa 521"
read -p "[INPUT] Enter choice (default: 1): " key_choice
key_choice=${key_choice:-1}

case "$key_choice" in
    1) key_type="ed25519"; key_opts=(-t ed25519 -a 100) ;;
    2) key_type="rsa";     key_opts=(-t rsa -b 4096 -a 100) ;;
    3) key_type="ecdsa";   key_opts=(-t ecdsa -b 521 -a 100) ;;
    *) echo "[ERROR] Invalid choice: $key_choice"; exit 1 ;;
esac
echo "[INFO] Key type: $key_type"

# === 3. Key file name ===
read -p "[INPUT] Enter key file name (default: id_$key_type): " key_name
key_name=${key_name:-id_$key_type}

# Plain name goes into ~/.ssh; a path (contains /) is used as-is
if [[ "$key_name" == */* ]]; then
    key_path="${key_name/#\~/$HOME}"
    mkdir -p "$(dirname "$key_path")"
else
    key_path="$SSH_DIR/$key_name"
fi
echo "[INFO] Key file: $key_path"

if [ -e "$key_path" ] || [ -e "$key_path.pub" ]; then
    read -p "[INPUT] $key_path already exists. Overwrite? (y/N): " overwrite
    if [[ ! "$overwrite" =~ ^[Yy]$ ]]; then
        echo "[INFO] Cancelled, existing key kept"
        exit 0
    fi
    rm -f "$key_path" "$key_path.pub"
fi

# === 4. Key comment ===
default_comment="$(whoami)@$(hostname)"
read -p "[INPUT] Enter key comment (default: $default_comment): " key_comment
key_comment=${key_comment:-$default_comment}
echo "[INFO] Key comment: $key_comment"

# === 5. Generate key (ssh-keygen asks for the passphrase; empty = none) ===
echo "[INFO] Generating key, enter a passphrase when asked (leave empty for none)..."
ssh-keygen "${key_opts[@]}" -C "$key_comment" -f "$key_path"
chmod 600 "$key_path"
chmod 644 "$key_path.pub"

# === 6. Add to authorized_keys? ===
read -p "[INPUT] Add public key to $AUTH_KEYS? (y/N): " add_auth
if [[ "$add_auth" =~ ^[Yy]$ ]]; then
    touch "$AUTH_KEYS"
    chmod 600 "$AUTH_KEYS"
    pub_key=$(cat "$key_path.pub")
    if grep -qxF "$pub_key" "$AUTH_KEYS"; then
        echo "[INFO] Public key already in $AUTH_KEYS, skipped"
    else
        # Make sure the file ends with a newline before appending
        if [ -s "$AUTH_KEYS" ] && [ -n "$(tail -c1 "$AUTH_KEYS")" ]; then
            echo >> "$AUTH_KEYS"
        fi
        echo "$pub_key" >> "$AUTH_KEYS"
        echo "[INFO] Public key added to $AUTH_KEYS"
    fi
else
    echo "[INFO] Skipped authorized_keys"
fi

# === 7. Summary ===
echo "[INFO] Key fingerprint:"
ssh-keygen -lf "$key_path.pub"
echo "[INFO] Public key:"
cat "$key_path.pub"

echo "[DONE] SSH key created"
echo "       Private key: $key_path"
echo "       Public key : $key_path.pub"
