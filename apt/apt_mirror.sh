#!/bin/bash
# This script needs to be executed as root!
# For Ubuntu 24.04+ (deb822 /etc/apt/sources.list.d/ubuntu.sources format)

set -e  # Exit script if there is an error

clear

echo "Select a mirror:"
echo "  1. Taiwan: free.nchc.org.tw"
echo "  2. Taiwan: mirror.twds.com.tw"
echo "  3. US: mirrors.kernel.org"
echo "  4. Customized"
while true; do
    read -r -p "Enter choice [1-4]: " choice
    case "$choice" in
        1) MIRROR="free.nchc.org.tw"; break ;;
        2) MIRROR="mirror.twds.com.tw"; break ;;
        3) MIRROR="mirrors.kernel.org"; break ;;
        4)
            read -r -p "Enter mirror host (e.g. mirror.example.com): " MIRROR
            # Strip any protocol prefix and trailing slashes
            MIRROR="${MIRROR#http://}"
            MIRROR="${MIRROR#https://}"
            MIRROR="${MIRROR%%/}"
            if [ -n "$MIRROR" ]; then break; fi
            echo "[WARN] Mirror host cannot be empty."
            ;;
        *) echo "[WARN] Invalid choice, please enter 1-4." ;;
    esac
done

echo
echo "Select distribution:"
echo "  1. ubuntu"
echo "  2. debian"
while true; do
    read -r -p "Enter choice [1-2]: " choice
    case "$choice" in
        1) DISTRO="ubuntu"; break ;;
        2) DISTRO="debian"; break ;;
        *) echo "[WARN] Invalid choice, please enter 1-2." ;;
    esac
done

MIRROR_URL="http://$MIRROR/$DISTRO"

clear

echo "[INFO] Using mirror: $MIRROR_URL"

echo "[INFO] Checking OS"
. /etc/os-release
if [ "$ID" != "$DISTRO" ]; then
    echo "[WARN] Selected $DISTRO but detected ID=$ID. Continuing anyway."
fi

if [ "$DISTRO" = "ubuntu" ]; then
    DEB822_FILE="/etc/apt/sources.list.d/ubuntu.sources"
else
    DEB822_FILE="/etc/apt/sources.list.d/debian.sources"
fi
LEGACY_FILE="/etc/apt/sources.list"

replace_mirror() {
    local file="$1"
    echo "[INFO] Backing up $file"
    cp "$file" "$file.bak.$(date +%s)"

    echo "[INFO] Pointing apt sources in $file to $MIRROR_URL"
    if [ "$DISTRO" = "ubuntu" ]; then
        sudo sed -i \
            -e "s|https\?://[a-zA-Z0-9.-]*archive\.ubuntu\.com/ubuntu|$MIRROR_URL|g" \
            -e "s|https\?://[a-zA-Z0-9.-]*security\.ubuntu\.com/ubuntu|$MIRROR_URL|g" \
            -e "s|https\?://[a-zA-Z0-9.-]*ports\.ubuntu\.com/ubuntu-ports|$MIRROR_URL-ports|g" \
            "$file"
    else
        sudo sed -i \
            -e "s|https\?://deb\.debian\.org/debian\b|$MIRROR_URL|g" \
            -e "s|https\?://ftp\.[a-zA-Z0-9.-]*debian\.org/debian\b|$MIRROR_URL|g" \
            "$file"
    fi
}

if [ -f "$DEB822_FILE" ]; then
    replace_mirror "$DEB822_FILE"
elif [ -f "$LEGACY_FILE" ]; then
    replace_mirror "$LEGACY_FILE"
else
    echo "[ERROR] No apt sources file found at $DEB822_FILE or $LEGACY_FILE"
    exit 1
fi

echo "[INFO] Updating apt"
sudo apt update

clear

echo "[INFO] apt sources now point to $MIRROR_URL"
