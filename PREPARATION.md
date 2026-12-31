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
3. Select the WSL2 engine and Linux containers; enable integration for your Ubuntu distribution in Docker Desktop settings
4. Start Docker Desktop

#### Install Pack CLI
```bash
# In an x86_64 WSL2 terminal (not PowerShell or Git Bash)
curl -L https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-linux.tgz | tar xz
sudo mv pack /usr/local/bin/
```

Run the remaining Bash commands inside the same WSL2 distribution. Keep the
downloaded workshop in your Linux home directory, for example
`~/build-patch-ship`, rather than mixing Windows and Linux executable paths.
Check that `docker info --format '{{.OSType}}'` prints `linux`.
Windows ARM64 has not been validated; the offline kit contains AMD64 images.

### Windows (Git Bash) - Alternative

If you have Git for Windows installed, you can use Git Bash as an alternative to WSL2.

#### Install Docker Desktop for Windows
1. Download Docker Desktop for Windows from https://www.docker.com/products/docker-desktop
2. Run the installer
3. Start Docker Desktop in Linux-container mode

#### Install Pack CLI
```bash
# After downloading and extracting the Windows ZIP using Explorer:
export PATH="$HOME/tools/pack:$PATH"
pack --version
```

Download [Pack 0.41.0 for Windows](https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-windows.zip)
and extract `pack.exe` into `$HOME/tools/pack` (or adjust the path above).
Use the Windows executable in Git Bash, not the Linux WSL2 binary. Git for
Windows is only needed for this optional alternative; Git remains optional
for the workshop itself.

**Validation scope**: Git Bash shell checks and native Pack execution passed on
a Windows Server 2022 runner. Docker was simulated in the preparation test.
Windows 10/11 with Docker Desktop still needs a full workshop rehearsal.
See [actual test results](PREPARATION-VALIDATION.md).

### Windows (PowerShell) - Manual Setup

If you cannot use WSL2 or Git Bash, you can prepare your environment manually using PowerShell.

#### Install Docker Desktop for Windows
1. Download Docker Desktop for Windows from https://www.docker.com/products/docker-desktop
2. Run the installer
3. Start Docker Desktop in Linux-container mode

#### Install Pack CLI
```powershell
# Download Windows binary
Invoke-WebRequest -Uri https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-windows.zip -OutFile pack.zip
Expand-Archive -Path pack.zip -DestinationPath "$HOME/tools/pack" -Force
$env:Path = "$HOME/tools/pack;$env:Path"
pack --version
```

The PATH update lasts for this PowerShell session. Alternatively add the
extraction directory to your user PATH using Windows settings.

#### Manual Validation
```powershell
# Verify Docker
docker --version
docker info --format '{{.OSType}}'
docker run hello-world

# Verify Pack CLI
pack --version

# Pre-download images (optional, recommended)
docker pull paketobuildpacks/builder-jammy-base:latest
docker pull paketobuildpacks/run-jammy-base:latest
```

Confirm the Docker server reports `linux`, Pack reports a stable version
`0.41.0` or newer, and every command succeeds (`$LASTEXITCODE` is `0`
immediately after each Docker or Pack command). PowerShell does not stop
automatically when a native command fails. No PowerShell preparation script
is provided; continue with the shell notes in [WORKSHOP.md](WORKSHOP.md).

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
curl -fL https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-macos.tgz | tar xz
sudo mv pack /usr/local/bin/
```

### Apple Silicon (M1/M2/M3)

#### Install Docker Desktop
1. Download Docker Desktop for Mac (Apple Silicon) from https://www.docker.com/products/docker-desktop
2. Run the installer
3. Start Docker Desktop

#### Install Pack CLI
```bash
curl -fL https://github.com/buildpacks/pack/releases/download/v0.41.0/pack-v0.41.0-macos-arm64.tgz | tar xz
sudo mv pack /usr/local/bin/
```

**ARM64 Note**: The workshop's existing offline images are AMD64. Apple Silicon
uses Docker Desktop's AMD64 emulation for those images. Native ARM64 image
builds are outside the validated workflow.

## Validate Your Setup

### Option 1: Run the Preparation Script (Recommended)

The preparation script validates your environment and downloads required images.

```bash
# Clone or download the repository
# Then run the preparation script
bash scripts/prepare.sh
```

**Note**: The preparation script requires Bash. For Windows users:
- **WSL2**: Recommended environment; execution inside WSL2 has not been tested here
- **Git Bash**: Shell/native Pack checks passed on Server 2022; Docker Desktop integration remains untested
- **PowerShell**: Use manual validation below

### Option 2: Manual Validation

If you cannot run the preparation script, validate manually:

Use the PowerShell block above on Windows. The following commands are for
Bash on macOS, Linux or WSL2. Run from the extracted repository root.
The preparation script requires Bash 3.2 or newer and the standard `uname`
utility; it does not require `jq`, `numfmt`, or a local Go installation.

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
- Actual execution results and test scope are recorded in
  [PREPARATION-VALIDATION.md](PREPARATION-VALIDATION.md).
- Earlier workshop execution used macOS on Apple Silicon with AMD64
  container images. This is not evidence of testing every Mac model.

### Untested Configurations
- **macOS Intel**: No execution environment available for this patch
- **Windows 10/11, WSL2 and Docker Desktop**: Full participant workflow untested;
  Server 2022 Git Bash/native Pack checks passed with Docker simulated
- **PowerShell**: Pack download, extraction, checksum and version check executed
  on Server 2022; complete manual workshop not executed
- **Linux desktop distributions**: No complete participant build/rebase rehearsal
  performed for this patch; container shell tests are reported separately
- **Native ARM64 application builds**: Not covered in this workshop
- **Other container runtimes**: Podman, containerd (not tested)

## Architecture Notes

- **AMD64 (Intel/AMD)**: Architecture of the offline kit; this does not establish testing on every host OS
- **ARM64 (Apple Silicon)**: Works via AMD64 emulation (acceptable for workshop)
- Native ARM64 builds require ARM64-specific builder (not covered in this workshop)

## Need Help?

If you encounter issues not covered here, please arrive early to the workshop for troubleshooting assistance.

## What's Next

Once your environment is prepared, you're ready for the workshop! See [WORKSHOP.md](WORKSHOP.md) for the hands-on exercises.
