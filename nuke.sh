#!/bin/bash
# Remove the Lattice Radiant container and image completely
echo "This will remove the lattice-radiant container and image."
read -p "Are you sure? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    docker rm -f lattice-radiant 2>/dev/null
    docker rmi lattice-radiant 2>/dev/null
    echo "Done. Container and image removed."
fi
