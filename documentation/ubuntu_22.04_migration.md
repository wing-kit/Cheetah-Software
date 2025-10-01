# Ubuntu 22.04 LTS Migration Guide

This guide provides instructions for migrating the MIT Cheetah-Software to Ubuntu 22.04 LTS.

## Overview

Ubuntu 22.04 LTS (Jammy Jellyfish) is now the recommended platform for building and running Cheetah-Software. This guide covers:
- System requirements
- Installation of dependencies
- Building the software
- Known issues and solutions
- Differences from previous Ubuntu versions

## System Requirements

- **OS**: Ubuntu 22.04 LTS (64-bit)
- **RAM**: Minimum 4GB, recommended 8GB+
- **Disk**: Minimum 10GB free space
- **CPU**: x86_64 architecture with AVX support recommended

## Quick Installation

### Automated Setup (Recommended)

For a fresh Ubuntu 22.04 installation, use the provided setup script:

```bash
cd Cheetah-Software
./scripts/setup_ubuntu_22.04.sh
```

This script will:
1. Update package lists
2. Install all required system packages
3. Build and install LCM from source
4. Configure the system for development

### Manual Installation

If you prefer to install dependencies manually or need more control:

#### 1. Update System
```bash
sudo apt update
sudo apt upgrade -y
```

#### 2. Install Core Dependencies
```bash
sudo apt install -y mesa-common-dev freeglut3-dev coinor-libipopt-dev \
    libblas-dev liblapack-dev gfortran cmake gcc g++ build-essential \
    libglib2.0-dev qtbase5-dev libqt5gamepad5-dev libeigen3-dev \
    default-jdk git wget curl
```

#### 3. Install LCM
```bash
cd /tmp
git clone https://github.com/lcm-proj/lcm.git
cd lcm
mkdir build && cd build
cmake ..
make -j$(nproc)
sudo make install
sudo ldconfig
```

#### 4. Verify Installation
```bash
# Check LCM
lcm-gen --version

# Check Qt
qmake --version

# Check Eigen
dpkg -l | grep libeigen3-dev
```

## Building Cheetah-Software

### Standard Build (Simulation and Development)

```bash
cd Cheetah-Software
cd scripts
./make_types.sh
cd ..
mkdir build
cd build
cmake ..
make -j$(nproc)
```

### Mini Cheetah Build (For Robot Deployment)

```bash
mkdir mc-build
cd mc-build
cmake -DMINI_CHEETAH_BUILD=TRUE ..
../scripts/make_types.sh
make -j$(nproc)
```

### Build Without Simulator

If you only need the robot code without the simulator:

```bash
mkdir build
cd build
cmake -DNO_SIM=ON ..
make -j$(nproc)
```

## Testing

After building, run the test suite:

```bash
cd build
./common/test-common
```

Expected output should show all tests passing:
```
[----------] Global test environment tear-down
[==========] XX tests from X test cases ran. (X ms total)
[  PASSED  ] XX tests.
```

**Note**: Some tests may occasionally fail:
- **OSQP tests**: The solver is nondeterministic; rerun if it fails
- **CASADI tests**: May fail due to runtime library loading issues (can be ignored if not using CASADI)

## Key Changes from Ubuntu 18.04/20.04

### Package Names
- Qt5 packages use standard naming: `qtbase5-dev` and `libqt5gamepad5-dev`
- Eigen3 is available as `libeigen3-dev` (no manual compilation needed)
- Java JDK uses `default-jdk` package

### LCM Installation
- Ubuntu 22.04 repositories may not have the latest LCM
- Building from source ensures compatibility with Java extensions
- LCM 1.4.0+ is recommended for best compatibility

### Compiler Compatibility
- GCC 11.x is default (fully compatible)
- C++14 standard is used (well-supported)
- No changes needed to build flags

### Qt Framework
- Qt 5.15.x is available in Ubuntu 22.04 repositories
- Gamepad support is included in `libqt5gamepad5-dev`
- No need to download Qt installer manually

## Known Issues and Solutions

### Issue 1: LCM Java Bindings Not Found

**Symptom**: LCM builds but Java bindings are missing

**Solution**:
```bash
# Ensure Java is installed before building LCM
sudo apt install default-jdk
# Rebuild LCM
cd /tmp/lcm/build
make clean
cmake ..
make -j$(nproc)
sudo make install
```

### Issue 2: Qt MOC Compiler Not Found

**Symptom**: CMake error about missing Qt MOC

**Solution**:
```bash
sudo apt install qtbase5-dev-tools qt5-qmake
```

### Issue 3: Gamepad Not Detected

**Symptom**: "Found 0 joystick" message in simulator

**Solution**:
1. Check USB connection
2. Verify gamepad mode switch is set to "X"
3. Check permissions:
```bash
sudo chmod a+rw /dev/input/js0
```
4. Or add user to input group:
```bash
sudo usermod -a -G input $USER
# Log out and back in
```

### Issue 4: Shared Library Not Found at Runtime

**Symptom**: Error loading .so files when running executables

**Solution**:
```bash
sudo ldconfig
# Or add to LD_LIBRARY_PATH
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
```

### Issue 5: CMake Version Issues

**Symptom**: CMake reports version incompatibility

**Solution**: Ubuntu 22.04 comes with CMake 3.22+, which is sufficient. If issues persist:
```bash
sudo apt install cmake cmake-curses-gui
```

## Performance Considerations

### Compiler Optimizations
The default build uses `-O3 -march=native` for optimization. On Ubuntu 22.04:
- GCC 11 provides better auto-vectorization
- AVX2 instructions are utilized if available
- No changes needed to CMakeLists.txt

### Real-Time Performance
For robot deployment, consider:
```bash
# Check kernel version
uname -r

# For better real-time performance, consider RT kernel patches
# (Optional, not required for most use cases)
```

## Mini Cheetah Robot Considerations

### Network Configuration
The network setup scripts work unchanged on Ubuntu 22.04:
```bash
./scripts/config_network_lcm.sh -I <network_interface>
```

### SSH to Robot
Default settings remain the same:
```bash
ssh user@10.0.0.34
```

### Deploying to Robot
Use the standard deployment script:
```bash
cd mc-build
../scripts/send_to_mini_cheetah.sh user/MIT_Controller/mit_ctrl
```

## Additional Tools

### Development Tools (Optional)

```bash
# Code formatting
sudo apt install clang-format

# Debugging
sudo apt install gdb valgrind

# Version control
sudo apt install git-gui gitk

# Code editor (if needed)
sudo apt install vim emacs nano
```

### Visualization Tools

```bash
# For LCM debugging
cd build
../scripts/launch_lcm_spy.sh

# If Java version issues occur
../scripts/launch_lcm_spy_jdk_fix.sh
```

## Docker Alternative

For containerized deployment (optional), create a Dockerfile:

```dockerfile
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt install -y \
    mesa-common-dev freeglut3-dev coinor-libipopt-dev \
    libblas-dev liblapack-dev gfortran cmake gcc g++ \
    build-essential libglib2.0-dev qtbase5-dev \
    libqt5gamepad5-dev libeigen3-dev default-jdk git

# Install LCM
RUN cd /tmp && git clone https://github.com/lcm-proj/lcm.git && \
    cd lcm && mkdir build && cd build && \
    cmake .. && make -j$(nproc) && make install && ldconfig

WORKDIR /workspace
```

## Troubleshooting

### Build Errors
1. Clean build directory: `rm -rf build && mkdir build`
2. Regenerate LCM types: `cd scripts && ./make_types.sh`
3. Clear CMake cache: `rm -rf CMakeCache.txt CMakeFiles/`

### Runtime Errors
1. Check library paths: `ldd <executable>`
2. Verify LCM installation: `pkg-config --libs lcm`
3. Check Qt installation: `pkg-config --libs Qt5Core`

### Getting Help
- Check documentation in `documentation/`
- Review CMake output for specific errors
- Ensure all dependencies are installed correctly

## Summary

Ubuntu 22.04 LTS provides excellent support for Cheetah-Software with:
- ✅ All dependencies available via apt
- ✅ Modern compiler toolchain (GCC 11)
- ✅ Stable Qt 5.15.x packages
- ✅ Better long-term support (until 2027)
- ✅ Improved performance and security

The migration process is straightforward, and the provided scripts automate most of the setup.

## References

- [Official Getting Started Guide](getting_started.md)
- [Running Mini Cheetah Guide](running_mini_cheetah.md)
- [LCM Documentation](https://lcm-proj.github.io/)
- [Qt Documentation](https://doc.qt.io/)
- [Eigen Documentation](http://eigen.tuxfamily.org/)
