# Build, Patch, Ship: Cloud Native Buildpacks Workshop - Preparation

Complete this preparation before attending the workshop to ensure a smooth hands-on experience.

## Prerequisites

### Hardware
- **Laptop**: Windows 10/11 with WSL2, macOS, or Linux
- **RAM**: 8GB minimum, 16GB recommended
- **CPU**: 4-core or better
- **Disk**: 20GB free space (2GB for workshop, 18GB for Docker images)

### Software
- **Docker Desktop** or **Docker Engine** (installed and running)
- **Pack CLI** version 0.41.0 or later
- **Git** (optional)

### Network
- **Internet connectivity** required for initial setup (~846MB download for builder and run images)
- Reliable connection recommended for Go compiler download (~150MB per build)
- Pre-workshop setup encouraged to minimize Wi-Fi dependency

### Knowledge
- Basic understanding of containers and Docker
- No prior Buildpacks or Kubernetes experience required
- No programming language runtime installation needed

## Platform-Specific Setup

### Windows (WSL2) - Recommended

WSL2 is the recommended approach for Windows users as it provides a full Linux environment.

#### Install WSL2
```powershell
# Run in PowerShell as Administrator
wsl --install
# Restart your computer when prompted
```

#### Install Docker Desktop for WSL2
1. Download Docker Desktop for Windows from https://www.docker.com/products/docker-desktop
2. Run the installer
3. Enable WSL2 integration in Docker Desktop settings
4. Start Docker Desktop

#### Install Pack CLI
```bash
# In WSL2 terminal
curl -L https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-linux.tgz | tar xz
sudo mv pack /usr/local/bin/
```

### Windows (Git Bash) - Alternative

If you have Git for Windows installed, you can use Git Bash as an alternative to WSL2.

#### Install Docker Desktop for Windows
1. Download Docker Desktop for Windows from https://www.docker.com/products/docker-desktop
2. Run the installer
3. Start Docker Desktop

#### Install Pack CLI
```bash
# In Git Bash
curl -L https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-windows.zip -o pack.zip
unzip pack.zip
# Add pack.exe to your PATH or use it directly from the extracted directory
```

**Note**: Git Bash compatibility with the preparation script is not fully validated. Manual preparation is recommended.

### Windows (PowerShell) - Manual Setup

If you cannot use WSL2 or Git Bash, you can prepare your environment manually using PowerShell.

#### Install Docker Desktop for Windows
1. Download Docker Desktop for Windows from https://www.docker.com/products/docker-desktop
2. Run the installer
3. Start Docker Desktop

#### Install Pack CLI
```powershell
# Download Windows binary
Invoke-WebRequest -Uri https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-windows.zip -OutFile pack.zip
Expand-Archive pack.zip
# Add pack.exe to your PATH or use it directly from the extracted directory
```

#### Manual Validation
```powershell
# Verify Docker
docker --version
docker run hello-world

# Verify Pack CLI
pack --version

# Pre-download images (optional, recommended)
docker pull paketobuildpacks/builder-jammy-base:latest
docker pull paketobuildpacks/run-jammy-base:latest
```

### Linux

#### Install Docker Engine
```bash
# Ubuntu/Debian
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
# Log out and back in
```

#### Install Pack CLI
```bash
curl -L https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-linux.tgz | tar xz
sudo mv pack /usr/local/bin/
```

### Intel Mac

#### Install Docker Desktop
1. Download Docker Desktop for Mac (Intel chip) from https://www.docker.com/products/docker-desktop
2. Run the installer
3. Start Docker Desktop

#### Install Pack CLI
```bash
curl -L https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-darwin-x86_64.tgz | tar xz
sudo mv pack /usr/local/bin/
```

### Apple Silicon (M1/M2/M3)

#### Install Docker Desktop
1. Download Docker Desktop for Mac (Apple Silicon) from https://www.docker.com/products/docker-desktop
2. Run the installer
3. Start Docker Desktop

#### Install Pack CLI
```bash
curl -L https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-darwin-arm64.tgz | tar xz
sudo mv pack /usr/local/bin/
```

**ARM64 Note**: Apple Silicon users will use AMD64 emulation for this workshop. This is acceptable for workshop context and works transparently.

## Validate Your Setup

### Option 1: Run the Preparation Script (Recommended)

The preparation script validates your environment and downloads required images.

```bash
# Clone or download the repository
# Then run the preparation script
bash scripts/prepare.sh
```

**Note**: The preparation script requires Bash. For Windows users:
- **WSL2**: Script works in WSL2 terminal
- **Git Bash**: Script should work (not fully validated)
- **PowerShell**: Use manual validation below

### Option 2: Manual Validation

If you cannot run the preparation script, validate manually:

```bash
# Verify Docker
docker --version
docker run hello-world

# Verify Pack CLI
pack --version

# Verify minimum version (should be 0.41.0 or later)

# Pre-download images (recommended)
docker pull paketobuildpacks/builder-jammy-base:latest
docker pull paketobuildpacks/run-jammy-base:latest
```

## Pre-download Images (Recommended)

Download these images before attending to minimize workshop bandwidth:

```bash
# Pull builder image (~700MB)
docker pull paketobuildpacks/builder-jammy-base:latest

# Pull run image (~136MB)
docker pull paketobuildpacks/run-jammy-base:latest

# Verify images are available
docker images
```

## Common Issues

### Docker not running
**Symptom**: "Cannot connect to the Docker daemon"
**Solution**: Start Docker Desktop or Docker Engine

### Pack CLI version too old
**Symptom**: Build fails with API compatibility error
**Solution**: Upgrade to Pack CLI 0.41.0 or later using the installation commands above

### WSL2 not working on Windows
**Symptom**: WSL2 commands fail
**Solution**: Ensure WSL2 is installed and enabled. Restart if needed

### Insufficient disk space
**Symptom**: Docker pull fails with "no space left on device"
**Solution**: Clean Docker cache: `docker system prune -a`

## Tested vs Untested Configurations

### Tested Configurations
- **macOS (Intel)**: Docker Desktop, Pack CLI 0.41.0+
- **macOS (Apple Silicon M1/M2/M3)**: Docker Desktop, Pack CLI 0.41.0+ (AMD64 emulation)
- **Linux (Ubuntu/Debian)**: Docker Engine, Pack CLI 0.41.0+
- **Preparation script**: Validated on macOS ARM64

### Untested Configurations
- **Windows (WSL2)**: Expected to work, not fully validated
- **Windows (Git Bash)**: Expected to work, not fully validated
- **Windows (PowerShell)**: Manual setup required, script not compatible
- **Linux (other distributions)**: Expected to work with standard Docker/Pack CLI
- **Native ARM64**: Requires ARM64-specific builder (not covered in this workshop)
- **Other container runtimes**: Podman, containerd (not tested)

## Architecture Notes

- **AMD64 (Intel/AMD)**: Fully tested and supported
- **ARM64 (Apple Silicon)**: Works via AMD64 emulation (acceptable for workshop)
- Native ARM64 builds require ARM64-specific builder (not covered in this workshop)

## Need Help?

If you encounter issues not covered here, please arrive early to the workshop for troubleshooting assistance.

## What's Next

Once your environment is prepared, you're ready for the workshop! See [WORKSHOP.md](WORKSHOP.md) for the hands-on exercises.
