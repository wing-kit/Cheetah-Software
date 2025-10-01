#!/bin/bash
# Ubuntu 22.04 LTS Setup Script for MIT Cheetah-Software
# This script installs all dependencies needed to build and run the Cheetah-Software

set -e

echo "=========================================="
echo "MIT Cheetah-Software Ubuntu 22.04 Setup"
echo "=========================================="
echo ""

# Check Ubuntu version
if [ -f /etc/os-release ]; then
    . /etc/os-release
    if [[ "$VERSION_ID" != "22.04" ]]; then
        echo "WARNING: This script is designed for Ubuntu 22.04. You are running $VERSION_ID"
        read -p "Continue anyway? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
else
    echo "WARNING: Cannot detect Ubuntu version"
fi

echo "Step 1: Updating package lists..."
sudo apt update

echo ""
echo "Step 2: Installing system dependencies..."
sudo apt install -y \
    mesa-common-dev \
    freeglut3-dev \
    coinor-libipopt-dev \
    libblas-dev \
    liblapack-dev \
    gfortran \
    cmake \
    gcc \
    g++ \
    build-essential \
    libglib2.0-dev \
    qtbase5-dev \
    libqt5gamepad5-dev \
    libeigen3-dev \
    default-jdk \
    git \
    wget \
    curl

echo ""
echo "Step 3: Installing LCM (Lightweight Communications and Marshalling)..."

# Check if LCM is already installed
if ldconfig -p | grep -q liblcm.so; then
    echo "LCM appears to be already installed. Skipping..."
else
    echo "Building and installing LCM from source..."
    
    # Create temporary directory
    TMP_DIR=$(mktemp -d)
    cd "$TMP_DIR"
    
    # Clone and build LCM
    git clone https://github.com/lcm-proj/lcm.git
    cd lcm
    mkdir build
    cd build
    cmake ..
    make -j$(nproc)
    sudo make install
    
    # Update library cache
    sudo ldconfig
    
    # Clean up
    cd ~
    rm -rf "$TMP_DIR"
    
    echo "LCM installation complete!"
fi

echo ""
echo "=========================================="
echo "Installation Complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Clone the Cheetah-Software repository (if not already done):"
echo "   git clone https://github.com/mit-biomimetics/Cheetah-Software.git"
echo ""
echo "2. Build the software:"
echo "   cd Cheetah-Software"
echo "   cd scripts && ./make_types.sh && cd .."
echo "   mkdir build && cd build"
echo "   cmake .."
echo "   make -j$(nproc)"
echo ""
echo "3. Run tests:"
echo "   ./common/test-common"
echo ""
echo "For more information, see documentation/getting_started.md"
echo ""
