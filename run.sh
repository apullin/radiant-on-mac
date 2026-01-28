#!/bin/bash
# Run Lattice Radiant container with X11 forwarding

# Fixed MAC address for license - use this when requesting your license!
MAC_ADDRESS="02:42:de:ad:be:ef"

# Check if XQuartz is running
if ! pgrep -x "XQuartz" > /dev/null; then
    echo "Starting XQuartz..."
    open -a XQuartz
    sleep 3
fi

# Allow connections from localhost (needed for Docker)
xhost +localhost 2>/dev/null || echo "Note: xhost command not found, X11 may not work"

echo ""
echo "=============================================="
echo "  MAC Address: $MAC_ADDRESS"
echo "  Use this when requesting your Lattice license!"
echo "=============================================="
echo ""
echo "Shared folder: ./projects <-> /home/radiant/projects"
echo ""

# Check if the container already exists (stopped)
if docker ps -a --format '{{.Names}}' | grep -q '^lattice-radiant$'; then
    echo "Restarting existing container..."
    docker start -ai lattice-radiant
else
    echo "Creating new container..."
    echo "  Once inside, install with: sudo /tmp/radiant_installer.run"
    echo "  Then run: ~/lscc/radiant/2025.2/bin/lin64/radiant"
    echo ""
    docker run -it \
        --platform linux/amd64 \
        --mac-address="$MAC_ADDRESS" \
        -e DISPLAY=host.docker.internal:0 \
        -v /tmp/.X11-unix:/tmp/.X11-unix \
        -v "$(pwd)/projects:/home/radiant/projects" \
        --name lattice-radiant \
        lattice-radiant
fi
