# Lattice Radiant on x86_64 Linux
FROM --platform=linux/amd64 ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies for Lattice Radiant and X11
RUN apt-get update && apt-get install -y \
    libx11-6 \
    libxext6 \
    libxrender1 \
    libxtst6 \
    libxi6 \
    libfreetype6 \
    libfontconfig1 \
    libxft2 \
    libxmu6 \
    libxss1 \
    libxcursor1 \
    libxcomposite1 \
    libxdamage1 \
    libxfixes3 \
    libxrandr2 \
    libxinerama1 \
    libpng16-16 \
    libjpeg62 \
    libsm6 \
    libice6 \
    libglib2.0-0 \
    libgtk2.0-0 \
    libatk1.0-0 \
    libcairo2 \
    libpango-1.0-0 \
    libpangocairo-1.0-0 \
    libgdk-pixbuf2.0-0 \
    locales \
    ca-certificates \
    libnss3 \
    libnspr4 \
    libasound2 \
    libdbus-1-3 \
    xdg-utils \
    wget \
    csh \
    tcsh \
    ksh \
    libusb-1.0-0 \
    usbutils \
    sudo \
    libopengl0 \
    libgl1-mesa-glx \
    libgl1-mesa-dri \
    libgl1 \
    libegl1 \
    libxkbcommon0 \
    libxkbcommon-x11-0 \
    libxcb-xinerama0 \
    libxcb-cursor0 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-randr0 \
    libxcb-render-util0 \
    libxcb-shape0 \
    mesa-utils \
    iproute2 \
    firefox \
    && rm -rf /var/lib/apt/lists/*

# Generate locale
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# Create a non-root user for running Radiant
RUN useradd -m -s /bin/bash radiant && \
    echo "radiant ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers
RUN mkdir -p /usr/local/radiant && chown radiant:radiant /usr/local/radiant

# Copy the installer
COPY 2025.2.0.48.0_Radiant_lin.run /tmp/radiant_installer.run
RUN chmod +x /tmp/radiant_installer.run

# Override xdg-open to print URLs to terminal (external docs only)
# Firefox is installed as fallback so apps don't segfault probing for a browser
RUN printf '#!/bin/bash\necho "Open on Mac: $1"\n' > /usr/local/bin/xdg-open && \
    chmod +x /usr/local/bin/xdg-open

# Nice prompt
COPY bashrc /home/radiant/.bashrc

# Set working directory
WORKDIR /home/radiant

# Default to running as the radiant user
USER radiant

# Set display for X11 (OrbStack uses host.docker.internal)
ENV DISPLAY=host.docker.internal:0

# Force software rendering (no GPU in container, avoids blank Qt panels)
ENV LIBGL_ALWAYS_SOFTWARE=1
ENV QT_QUICK_BACKEND=software
ENV QMLSCENE_DEVICE=softwarecontext

CMD ["/bin/bash"]
