# Build, Patch, Ship: Cloud Native Buildpacks Workshop

**Duration**: 85 minutes
**Delivery Plans**: Plan A (Full Hands-On), Plan B (Offline Rebase), Plan C (Demo-Only)

## Workshop Overview

In this workshop, you'll learn how to build container images without Dockerfiles using Cloud Native Buildpacks, and how to update base OS layers without rebuilding your application.

**Learning Objectives:**
- Build applications without Dockerfiles using Pack CLI
- Inspect image metadata and layers
- Safely rebase images to update base layers
- Verify application layer preservation during rebase

**Prerequisites**: See [PREPARATION.md](PREPARATION.md)

## Agenda

| Time | Activity |
|------|----------|
| 0:00 | Introduction and Setup (10 min) |
| 0:10 | Lab 1: Build Without Dockerfile (8 min) |
| 0:18 | Lab 2: Run and Verify (5 min) |
| 0:23 | Lab 3: Inspect Image Layers (7 min) |
| 0:30 | Lab 4: Safe Rebase (10 min) |
| 0:40 | Lab 5: Verify Layer Preservation (5 min) |
| 0:45 | Discussion and Q&A (40 min) |

**Note**: Core hands-on exercises (Labs 1-5) are designed for ~45 minutes. If network is unavailable during Lab 1, switch immediately to Plan B offline rebase (see callout in Lab 1).

## Setup (10 minutes)

### Choose Your Shell and Working Directory

Use Bash on macOS, Linux or WSL2 for the Bash examples. On Windows, WSL2 is
recommended. Git Bash preparation checks passed on Windows Server 2022 with
Docker simulated; the full Windows build/rebase workflow remains untested.
Native PowerShell uses the manual alternatives below. Docker Desktop must
use Linux containers.

Download and extract the repository ZIP, then open a terminal in its root
directory. Run preparation there before `cd sample-app`. Git is optional.
Quote paths containing spaces, for example `cd "/path/to/build-patch-ship"`.
In WSL2 use Linux paths; in PowerShell use Windows paths such as
`Set-Location "C:\Users\YourName\Downloads\build-patch-ship"`.

Docker and Pack commands below use single lines and need no environment
variables or command substitution. Do not copy Bash `export NAME=value` or
backslash line continuations into PowerShell: use `$env:NAME = 'value'` and
keep commands on one line. Docker's single-quoted `--format` templates below
contain no embedded quotes and can also be used in PowerShell.

For HTTP checks in PowerShell, replace `curl http://localhost:8080` with:

```powershell
(Invoke-WebRequest -UseBasicParsing -Uri http://localhost:8080).Content
```

This avoids the `curl` alias differences between PowerShell versions. Check
`$LASTEXITCODE` immediately after Docker and Pack commands before continuing.

### Verify Your Environment

```bash
# Check Docker
docker --version
docker ps

# Check Pack CLI
pack --version
```

Expected output:
- Docker version: 20.10.x or later
- Pack version: 0.41.0 or later

### Download Sample Application

```bash
# From the extracted repository root
cd sample-app
ls
```

You should see:
- `main.go` - Go application source
- `go.mod` - Go module file

## Lab 1: Build Without Dockerfile (8 minutes)

**Objective**: Build a container image without a Dockerfile using Cloud Native Buildpacks.

### Step 1: Build with Pack CLI

```bash
pack build sample-app --builder paketobuildpacks/builder-jammy-base
```

**What's happening**: Pack CLI detects your application type, downloads the appropriate buildpacks, and builds a container image automatically.

**⚠️ Plan B Checkpoint**: If this build fails due to network issues (e.g., timeout, pull failure), switch immediately to Plan B offline rebase. See "Plan B: Offline Rebase" section below.

### Expected Output

```
===> DETECTING
3 of 8 buildpacks participating
paketo-buildpacks/ca-certificates 3.14.8
paketo-buildpacks/go-dist         2.12.3
paketo-buildpacks/go-build        2.4.55

===> BUILDING
Paketo Buildpack for Go Distribution 2.12.3
  Installing Go 1.26.12
    Completed in 13s

Paketo Buildpack for Go Build 2.4.55
  Running 'go build -o /layers/paketo-buildpacks_go-build/targets/bin -buildmode pie -trimpath .'
    Completed in 35s

Successfully built image sample-app
```

### Step 2: Verify the Image

```bash
docker images sample-app
```

Expected output:
- Image name: sample-app
- Size: ~150MB
- Created timestamp

### Verification

✓ Image built successfully  
✓ No Dockerfile required  
✓ Buildpacks auto-detected

**Key Takeaway**: Cloud Native Buildpacks automatically detect your application type and build it without a Dockerfile.

---

## Lab 2: Run and Verify (5 minutes)

**Objective**: Run the built image and verify it works correctly.

### Step 1: Run the Container

```bash
docker run -d -p 8080:8080 --name sample-app-container sample-app
```

### Step 2: Verify the Application

```bash
curl http://localhost:8080
```

**Expected Output**:
```
Hello from Cloud Native Buildpacks!
```

### Step 3: Clean Up

```bash
docker stop sample-app-container
docker rm sample-app-container
```

### Verification

✓ Application starts successfully  
✓ HTTP endpoint responds correctly  
✓ Expected output received

**Key Takeaway**: Built images run just like any other container image.

---

## Lab 3: Inspect Image Layers (7 minutes)

**Objective**: Understand image structure and identify application vs. base layers.

### Step 1: Inspect Image Metadata

```bash
docker image inspect --format '{{range $key, $value := .Config.Labels}}{{println $key $value}}{{end}}' sample-app
```

**Expected Output** (key labels):
```
io.buildpacks.stack.id: io.buildpacks.stacks.jammy
io.buildpacks.stack.distro.name: ubuntu
io.buildpacks.stack.distro.version: 22.04
```

### Step 2: View Image History

```bash
docker history sample-app
```

**Expected Output**:
```
IMAGE          CREATED   CREATED BY                                      SIZE
sample-app     ...       Buildpacks Process Types                        23B
               ...       Buildpacks Launcher Config                      684B
               ...       Application Layer                               0B
               ...       Layer: 'targets' (Go buildpack)               9MB
               ...       Layer: 'helper' (CA certificates)              5MB
```

### Step 3: Extract Layer Digests

```bash
docker image inspect --format '{{range .RootFS.Layers}}{{println .}}{{end}}' sample-app
```

Save these layer digests for comparison after rebase.

These are uncompressed filesystem layer identifiers (DiffIDs) from Docker.
They are not the compressed blob digests in a registry manifest.

### Verification

✓ Stack ID identified (io.buildpacks.stacks.jammy)  
✓ Base OS identified (Ubuntu Jammy 22.04)  
✓ Application layers identified  
✓ Layer digests recorded

**Key Takeaway**: Container images consist of base OS layers (from run image) and application layers (from buildpacks).

---

## Lab 4: Safe Rebase (10 minutes)

**Objective**: Update the base OS layer without rebuilding the application.

### Step 1: Check Current Run Image

```bash
pack inspect sample-app
```

**Expected Output**:
```
Stack: io.buildpacks.stacks.jammy

Run Images:
  paketobuildpacks/run-jammy-base:0.1.200
```

### Step 2: Rebase Without --force

```bash
pack rebase sample-app --run-image paketobuildpacks/run-jammy-base:latest
```

**What's happening**: Pack replaces the base OS layer with a newer version while preserving your application layer.

### Expected Output

```
Rebasing 'sample-app' on run image 'paketobuildpacks/run-jammy-base:latest'
Saving sample-app...
Successfully rebased image 'sample-app'
```

**Note**: This succeeds without --force because both run images share the same stack ID (io.buildpacks.stacks.jammy).

### Step 3: Verify Rebase

```bash
docker images sample-app
```

Expected output:
- Image ID changed
- Size may be slightly different
- Name remains sample-app

### Verification

✓ Rebase completed without --force  
✓ No compatibility errors  
✓ Image ID changed (base layer updated)

**Key Takeaway**: Rebase updates base OS layers without rebuilding the application, preserving your code.

---

## Lab 5: Verify Layer Preservation (5 minutes)

**Objective**: Confirm that application layers remain unchanged after rebase.

### Step 1: Compare Layer Digests

```bash
docker image inspect --format '{{range .RootFS.Layers}}{{println .}}{{end}}' sample-app
```

Compare with the layer digests you saved in Lab 3.

**Expected Result**: Application layer digests are identical. Only base OS layer digests differ.

### Step 2: Run Rebased Image

```bash
docker run -d -p 8080:8080 --name sample-app-container sample-app
```

### Step 3: Verify Application Still Works

```bash
curl http://localhost:8080
```

**Expected Output**:
```
Hello from Cloud Native Buildpacks!
```

### Step 4: Clean Up

```bash
docker stop sample-app-container
docker rm sample-app-container
```

### Verification

✓ Application layer digests identical  
✓ Only base OS layers changed  
✓ Application functionality unchanged  
✓ HTTP response identical to original

**Key Takeaway**: Rebase preserves your application layer while updating the base OS layer, ensuring your code remains unchanged.

---

## Plan B Checkpoint: Offline Rebase (15 minutes)

**⚠️ If network is unavailable or slow, switch to Plan B here.**

### Plan B Overview

If you cannot download images or build due to network issues, use the offline rebase kit provided by the instructor.

### Step 1: Load Images from Kit

The instructor will provide the offline kit via USB drive or download link.

Download the [unchanged AMD64 kit and checksum file from v1.0.0](https://github.com/Paranitharan1110/build-patch-ship/releases/tag/v1.0.0-devcarnival-2027)
before losing internet access. Extract it into a separate folder and open a
terminal there; the following `docker load` paths are relative to that folder.
In Bash, use `tar -xzf build-patch-ship-offline-kit-amd64.tar.gz`.
On Windows use `tar.exe -xzf build-patch-ship-offline-kit-amd64.tar.gz`, then
`Set-Location` to the extraction folder in PowerShell.

Compare the kit's SHA256 with `sha256-checksums.txt` before extracting:

```bash
# macOS
shasum -a 256 build-patch-ship-offline-kit-amd64.tar.gz
# Linux / WSL2 (use instead of shasum)
sha256sum build-patch-ship-offline-kit-amd64.tar.gz
```

```powershell
Get-FileHash -Algorithm SHA256 .\build-patch-ship-offline-kit-amd64.tar.gz
```

```bash
# Load prebuilt application image
docker load -i sample-app-clean.tar

# Load original run image
docker load -i run-jammy-base-0.1.200.tar

# Load updated run image
docker load -i run-jammy-base-latest.tar
```

### Step 2: Verify Images Loaded

```bash
docker images
```

Expected output: All three images should be listed.

### Step 3: Rebase Offline

```bash
pack rebase sample-app-clean --run-image paketobuildpacks/run-jammy-base:latest
```

### Step 4: Verify Rebase

```bash
docker run -d -p 8080:8080 --name sample-app-container sample-app-clean
curl http://localhost:8080
```

Expected output:
```
Hello from Cloud Native Buildpacks!
```

### Step 5: Clean Up

```bash
docker stop sample-app-container
docker rm sample-app-container
```

### Verification

✓ Images loaded without network  
✓ Rebase completed offline  
✓ Application functionality verified

**Key Takeaway**: Offline rebase provides a fallback for network-constrained environments.

---

## Discussion and Q&A (25 minutes)

### Topics for Discussion

1. **Build vs. Rebase**: When to use each approach
2. **Security Implications**: How rebase enables quick patching
3. **Production Use Cases**: When Buildpacks are appropriate
4. **Limitations**: What Buildpacks cannot do
5. **Next Steps**: Where to learn more

### Common Questions

**Q: Can I use Buildpacks with any language?**  
A: Buildpacks support many languages (Java, Node.js, Python, Go, etc.). Check the Paketo buildpacks documentation for the full list.

**Q: Do I need a Dockerfile at all?**  
A: Not for basic applications. For complex customizations, you can still use Dockerfiles alongside Buildpacks.

**Q: How does this compare to traditional Docker builds?**  
A: Buildpacks automate the build process and provide consistent, reproducible builds across teams and environments.

**Q: Can I use my own base images?**  
A: Yes, but they must be CNB-compatible. For this workshop, we use official Paketo run images.

**Q: What about ARM64 vs. AMD64?**  
A: For this workshop, we use AMD64 images which work via emulation on ARM64 (Apple Silicon). Native ARM64 requires ARM64-specific builders.

---

## Additional Resources

See [REFERENCES.md](REFERENCES.md) for:
- Command cheat sheet
- Troubleshooting guide
- Further reading on Cloud Native Buildpacks
- Paketo buildpacks documentation

---

## Summary

In this workshop, you learned:

✓ How to build without Dockerfiles using Pack CLI  
✓ How to run and verify Buildpacks-built images  
✓ How to inspect image metadata and layers  
✓ How to safely rebase to update base layers  
✓ How to verify application layer preservation  
✓ How to perform offline rebase as a fallback  

**Thank you for attending!**
