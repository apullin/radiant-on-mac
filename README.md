# Lattice Radiant on macOS via Docker

Run [Lattice Radiant](https://www.latticesemi.com/Products/DesignSoftwareAndIP/FPGAandLDS/Radiant) (x86_64 Linux) on an Apple Silicon Mac using Docker and X11 forwarding.

Tested with Radiant 2025.2 on macOS (ARM) with OrbStack. I've tried using it a bit - it seems to work very well!

## Prerequisites

- **[OrbStack](https://orbstack.dev/)** - Docker runtime for macOS (handles x86_64 emulation via Rosetta 2). Docker Desktop may also work but is untested.
- **[XQuartz](https://www.xquartz.org/)** - X11 server for macOS. After installing, open XQuartz and enable **Settings > Security > Allow connections from network clients**.
- **Lattice Radiant Linux installer** - Download the `.run` file from [Lattice's website](https://www.latticesemi.com/Products/DesignSoftwareAndIP/FPGAandLDS/Radiant) (requires a Lattice account). Place it in this directory. The Dockerfile expects the filename `2025.2.0.48.0_Radiant_lin.run` - update the `COPY` line if your version differs.

## Setup

### 1. Build the Docker image

```bash
./build.sh
```

This builds an x86_64 Ubuntu 20.04 image with all the X11/Qt/GL dependencies Radiant needs. The ~5.8GB installer is copied into the image.

### 2. Start the container

```bash
./run.sh
```

This will:
- Start XQuartz if it isn't running
- Allow X11 connections from localhost
- Create a new container (first run) or restart the existing one (subsequent runs)
- Set a fixed MAC address (`02:42:de:ad:be:ef`) for license binding

### 3. Install Radiant (first run only)

Inside the container:

```bash
sudo /tmp/radiant_installer.run
```

Accept the defaults. It installs to `~/lscc/radiant/2025.2/`.

### 4. License setup

You need a license from Lattice tied to the container's MAC address.

1. Run `cat /sys/class/net/eth0/address` inside the container to confirm the MAC (should be `02:42:de:ad:be:ef`)
2. Request a node-locked license from [Lattice Licensing](https://www.latticesemi.com/Support/Licensing) using that MAC
3. Place the `license.dat` file in the `./projects/` folder on your Mac
4. Inside the container, copy it into place:

```bash
cp ~/projects/license.dat ~/lscc/radiant/2025.2/license/license.dat
```

### 5. Launch Radiant

```bash
~/lscc/radiant/2025.2/bin/lin64/radiant
```

The GUI renders over X11 to XQuartz on your Mac.

## Shared folder

The `./projects/` directory on your Mac is bind-mounted to `/home/radiant/projects` inside the container. This is the easiest way to move files in and out:

- **Import designs:** Drop `.v`, `.lpf`, constraint files, etc. into `./projects/` on your Mac. They appear instantly inside the container at `~/projects/`.
- **Export results:** Save bitstreams, reports, and other build outputs to `~/projects/` inside the container. Pick them up from `./projects/` on your Mac.
- **License file:** You can also use this folder to shuttle in your `license.dat` (see step 4 above).

The folder is created automatically on first run. Everything else in the container filesystem (including the Radiant installation) persists in the Docker container's writable layer - it survives `exit` and `docker start` but is destroyed by `./nuke.sh` or `docker rm`.

## Scripts

| Script | Purpose |
|--------|---------|
| `build.sh` | Build the Docker image |
| `run.sh` | Start or restart the container |
| `nuke.sh` | Remove the container and image completely |

## How it works

- The container runs x86_64 Linux under Rosetta 2 emulation (via OrbStack)
- Qt/OpenGL rendering is forced to software mode (`LIBGL_ALWAYS_SOFTWARE`, `QT_QUICK_BACKEND=software`) since there's no GPU passthrough
- X11 protocol forwards the GUI to XQuartz on the host
- `xdg-open` is overridden to print URLs to the terminal instead of launching a browser (Radiant opens external doc links this way)
- The container persists between runs (no `--rm`), so you only install once
- A fixed MAC address ensures your license stays valid across container restarts

## Troubleshooting

**Blank start page / Qt rendering issues:**
Make sure the software rendering env vars are set. They should be automatic via the container's `.bashrc`, but you can set them manually:
```bash
export LIBGL_ALWAYS_SOFTWARE=1
export QT_QUICK_BACKEND=software
export QMLSCENE_DEVICE=softwarecontext
```

**"Cannot connect to X server":**
- Make sure XQuartz is running
- Check that "Allow connections from network clients" is enabled in XQuartz settings
- Run `xhost +localhost` in a Mac terminal

**License errors:**
- Verify the MAC with `cat /sys/class/net/eth0/address`
- Check that `license.dat` is at `~/lscc/radiant/2025.2/license/license.dat`

**Segfault on startup:**
Earlier versions of this setup crashed when `xdg-open` couldn't find a browser. Firefox is now installed as a fallback, and `xdg-open` is overridden to just print URLs. If you still hit this, install Firefox inside the container: `sudo apt-get install -y firefox`
