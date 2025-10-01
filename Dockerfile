FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    git \
    wget \
    curl \
    pkg-config \
    gcc \
    g++ \
    gfortran \
    python3 \
    python3-pip \
    openjdk-11-jdk-headless \
    libeigen3-dev \
    libblas-dev \
    liblapack-dev \
    coinor-libipopt-dev \
    libglib2.0-dev \
    mesa-common-dev \
    freeglut3-dev \
    libglu1-mesa-dev \
    qtbase5-dev \
    qtbase5-dev-tools \
    qtchooser \
    qtgamepad5-dev \
    libqt5gamepad5 \
    libxkbcommon-x11-0 \
    libxrender1 \
    libxext6 \
    libx11-6 \
    libxrandr2 \
    libxi6 \
    libxcursor1 \
    libxinerama1 \
    libdbus-1-3 \
    libfontconfig1 \
    lcm \
    liblcm-dev \
    doxygen \
  && rm -rf /var/lib/apt/lists/*

# Our scripts expect lcm.jar in /usr/local/share/java. Provide a symlink on Ubuntu.
RUN mkdir -p /usr/local/share/java \
  && ln -sf /usr/share/java/lcm.jar /usr/local/share/java/lcm.jar || true

WORKDIR /workspace

# Default command opens a shell in the workspace. Mount your code at /workspace.
CMD ["bash"]

