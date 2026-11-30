#!/usr/bin/env bash
# Installs the system libraries Insight Viewer needs and a udev rule that lets
# non-root users access the device.
# Usage: ./install_deps.sh [--no-udev]
set -e

INSTALL_UDEV=1
[ "${1:-}" = "--no-udev" ] && INSTALL_UDEV=0

# ---- System libraries (Debian / Ubuntu) ----
# SDL2, OpenGL and GLU are tied to the graphics driver, so they come from the
# system instead of the package.
REQUIRED_PACKAGES=(
    libsdl2-2.0-0
    libopengl0
    libgl1
    libglu1-mesa
)

if command -v dpkg-query >/dev/null 2>&1 && command -v apt-get >/dev/null 2>&1; then
    MISSING=()
    for pkg in "${REQUIRED_PACKAGES[@]}"; do
        if dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed"; then
            echo "[OK] $pkg"
        else
            MISSING+=("$pkg")
        fi
    done
    if [ ${#MISSING[@]} -ne 0 ]; then
        echo "Installing: ${MISSING[*]}"
        sudo apt-get update
        sudo apt-get install -y "${MISSING[@]}"
    else
        echo "All required packages are already installed."
    fi
else
    echo "Not a Debian/Ubuntu system. Please install the equivalents of:"
    echo "  SDL2, OpenGL (libOpenGL.so.0), GLU (libGLU.so.1)"
fi

# ---- Device permissions ----
# Without this rule the camera (/dev/video*) and IMU (/dev/hidraw*) nodes are
# only accessible to root, and the viewer has to be started with sudo.
if [ "$INSTALL_UDEV" -eq 1 ]; then
    RULE_FILE=/etc/udev/rules.d/99-insight-viewer.rules
    echo "Installing udev rule: $RULE_FILE"
    sudo tee "$RULE_FILE" >/dev/null << 'RULES'
# Insight cameras (VID 3652 / PID 0b5c)
SUBSYSTEM=="usb", ATTR{idVendor}=="3652", ATTR{idProduct}=="0b5c", MODE="0666"
SUBSYSTEM=="video4linux", ATTRS{idVendor}=="3652", ATTRS{idProduct}=="0b5c", MODE="0666"
SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3652", ATTRS{idProduct}=="0b5c", MODE="0666"
RULES
    if command -v udevadm >/dev/null 2>&1; then
        sudo udevadm control --reload-rules
        sudo udevadm trigger
    fi
    echo "udev rule installed. Re-plug the device for it to take effect."
fi

echo "Done. Start the viewer with ./run.sh"
