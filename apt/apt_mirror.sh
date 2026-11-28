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

# Build a full URL from user input: keep it if it already has a scheme,
# otherwise treat it as a path on the selected mirror.
to_url() {
    local input="${1%%/}"
    input="${input#/}"
    case "$input" in
        http://*|https://*) echo "$input" ;;
        *) echo "http://$MIRROR/$input" ;;
    esac
}

echo "[INFO] Checking OS"
. /etc/os-release
echo "[INFO] Detected $PRETTY_NAME"

echo
echo "Select distribution:"
echo "  1. ubuntu"
echo "  2. debian"
echo "  3. Customized (enter source and security paths)"
SECURITY_URL=""
while true; do
    read -r -p "Enter choice [1-3]: " choice
    case "$choice" in
        1) DISTRO="ubuntu"; SOURCE_URL="http://$MIRROR/ubuntu"; break ;;
        2) DISTRO="debian"; SOURCE_URL="http://$MIRROR/debian"; break ;;
        3)
            # Customized: distro type follows the detected OS
            if [ "$ID" = "ubuntu" ] || [ "$ID" = "debian" ]; then
                DISTRO="$ID"
            elif [[ " $ID_LIKE " == *" ubuntu "* ]]; then
                DISTRO="ubuntu"
            elif [[ " $ID_LIKE " == *" debian "* ]]; then
                DISTRO="debian"
            else
                echo "[ERROR] Customized needs an Ubuntu or Debian based system (detected ID=$ID)."
                exit 1
            fi

            if [ "$DISTRO" = "ubuntu" ]; then
                default_source="ubuntu"; default_security="ubuntu"
            else
                default_source="debian"; default_security="debian-security"
            fi

            echo "[INFO] Enter a path on $MIRROR (e.g. $default_source) or a full URL (http://...)"
            read -r -p "Source path (default: $default_source): " source_input
            read -r -p "Security path (default: $default_security): " security_input
            SOURCE_URL="$(to_url "${source_input:-$default_source}")"
            SECURITY_URL="$(to_url "${security_input:-$default_security}")"
            break
            ;;
        *) echo "[WARN] Invalid choice, please enter 1-3." ;;
    esac
done

clear

echo "[INFO] Source URL:   $SOURCE_URL"
if [ -n "$SECURITY_URL" ]; then
    echo "[INFO] Security URL: $SECURITY_URL"
else
    echo "[INFO] Security URL: unchanged (official security server)"
fi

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

    echo "[INFO] Pointing apt sources in $file to $SOURCE_URL"
    if [ "$DISTRO" = "ubuntu" ]; then
        sudo sed -i \
            -e "s#https\?://[a-zA-Z0-9.-]*archive\.ubuntu\.com/ubuntu#$SOURCE_URL#g" \
            -e "s#https\?://[a-zA-Z0-9.-]*ports\.ubuntu\.com/ubuntu-ports#$SOURCE_URL-ports#g" \
            "$file"
        if [ -n "$SECURITY_URL" ]; then
            echo "[INFO] Pointing security sources in $file to $SECURITY_URL"
            sudo sed -i \
                -e "s#https\?://[a-zA-Z0-9.-]*security\.ubuntu\.com/ubuntu#$SECURITY_URL#g" \
                "$file"
        fi
    else
        # Match only the main archive path ("debian" followed by space, "/" or end
        # of line) so that ".../debian-security" is left alone.
        sudo sed -i \
            -e "s#https\?://deb\.debian\.org/debian\([[:space:]/]\|\$\)#$SOURCE_URL\1#g" \
            -e "s#https\?://ftp\.[a-zA-Z0-9.-]*debian\.org/debian\([[:space:]/]\|\$\)#$SOURCE_URL\1#g" \
            "$file"
        if [ -n "$SECURITY_URL" ]; then
            echo "[INFO] Pointing security sources in $file to $SECURITY_URL"
            sudo sed -i \
                -e "s#https\?://security\.debian\.org/debian-security#$SECURITY_URL#g" \
                -e "s#https\?://deb\.debian\.org/debian-security#$SECURITY_URL#g" \
                "$file"
        fi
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

echo "[INFO] apt sources now point to $SOURCE_URL"
if [ -n "$SECURITY_URL" ]; then
    echo "[INFO] security sources now point to $SECURITY_URL"
fi
