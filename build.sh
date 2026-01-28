#!/bin/bash
# Build the Lattice Radiant container

echo "Building Lattice Radiant container (x86_64 via Rosetta)..."
echo "This will take a while due to the large installer file (~5.8GB)"
echo ""

docker build --platform linux/amd64 -t lattice-radiant .
