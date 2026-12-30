# Build, Patch, Ship: Cloud Native Buildpacks - References

Additional resources and references after completing the workshop.

## Command Cheat Sheet

### Build Commands

```bash
# Build application without Dockerfile
pack build <image-name> --builder paketobuildpacks/builder-jammy-base

# Build with specific platform
pack build <image-name> --builder paketobuildpacks/builder-jammy-base --platform linux/amd64
```

### Run Commands

```bash
# Run container
docker run -d -p 8080:8080 --name <container-name> <image-name>

# Verify application
curl http://localhost:8080

# Stop and remove container
docker stop <container-name>
docker rm <container-name>
```

### Inspect Commands

```bash
# Inspect image metadata
docker inspect <image-name>

# View image history
docker history <image-name>

# View layer digests
docker inspect <image-name> | jq -r '.[0].RootFS.Layers[]'

# Inspect with Pack CLI
pack inspect <image-name>
```

### Rebase Commands

```bash
# Safe rebase (compatible run images)
pack rebase <image-name> --run-image paketobuildpacks/run-jammy-base:latest

# Rebase with force (if incompatible)
pack rebase <image-name> --run-image <run-image> --force
```

### Docker Image Commands

```bash
# List images
docker images

# Pull image
docker pull <image-name>

# Save image to tarball
docker save <image-name> -o <file>.tar

# Load image from tarball
docker load -i <file>.tar

# Clean up Docker cache
docker system prune -a
```

## Troubleshooting Guide

### Network Failures

#### Symptom: Docker pull timeout
**Cause**: Network connectivity issues or Docker Hub rate limiting  
**Solution**:
1. Check internet connection
2. Try again after a few minutes
3. Use pre-cached images from offline kit

#### Symptom: Pack build fails with network error
**Cause**: Go compiler download failed  
**Solution**:
1. Verify internet connection
2. Check if Go distribution is accessible
3. Use offline kit as fallback

### Architecture Differences

#### Symptom: "WARNING: image platform does not match detected host platform"
**Cause**: Running AMD64 image on ARM64 (Apple Silicon)  
**Solution**: This is expected and acceptable for workshop. Emulation will work transparently.

#### Symptom: "image platform linux/amd64 does not match requested platform linux/arm64"
**Cause**: Trying to build ARM64 image with AMD64-only builder  
**Solution**: Use AMD64 images which work via emulation. Native ARM64 requires ARM64-specific builder (not covered in this workshop).

### Docker Resource Limitations

#### Symptom: "no space left on device"
**Cause**: Insufficient disk space for Docker images  
**Solution**:
```bash
# Clean Docker cache
docker system prune -a

# Remove unused images
docker image prune -a

# Check disk usage
docker system df
```

#### Symptom: Build fails with memory error
**Cause**: Insufficient RAM allocated to Docker  
**Solution**:
- Increase Docker memory allocation in Docker Desktop settings
- Minimum: 4GB, Recommended: 8GB

### Pack CLI Compatibility

#### Symptom: "client version X is too old"
**Cause**: Pack CLI version too old for Docker API  
**Solution**:
```bash
# Upgrade Pack CLI to 0.41.0 or later
# See PREPARATION.md for installation instructions
```

#### Symptom: "failed to build: failed to fetch builder image"
**Cause**: Builder image not available or network issue  
**Solution**:
1. Verify builder image is pulled: `docker images paketobuildpacks/builder-jammy-base`
2. Pull manually: `docker pull paketobuildpacks/builder-jammy-base`
3. Use offline kit as fallback

## Further Reading

### Cloud Native Buildpacks
- [Official Documentation](https://buildpacks.io/docs/)
- [Pack CLI Reference](https://buildpacks.io/docs/tools/pack/)
- [CNB Specification](https://buildpacks.io/spec/)

### Paketo Buildpacks
- [Paketo Documentation](https://paketo.io/docs/)
- [Paketo Buildpacks List](https://paketo.io/buildpacks/)
- [Paketo Run Images](https://paketo.io/docs/reference/run-images/)

### Docker
- [Docker Documentation](https://docs.docker.com/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)

## Tested and Untested Configurations

### Tested Configurations ✓
- **Platform**: macOS (ARM64 host with AMD64 emulation)
- **Docker**: Docker Desktop 29.10.1
- **Pack CLI**: 0.41.0
- **Builder**: paketobuildpacks/builder-jammy-base
- **Run Images**: paketobuildpacks/run-jammy-base (latest and 0.1.200)
- **Architecture**: AMD64 (via emulation on ARM64)

### Untested Configurations ⚠️
- **Native AMD64 build on AMD64 hardware**: Not tested (no AMD64 hardware available)
- **Native ARM64 build on ARM64 hardware**: Not tested (no ARM64-specific builder available)
- **Windows WSL2**: Not tested in this validation
- **Linux**: Not tested in this validation
- **Intel Mac**: Not tested in this validation

**Note**: Untested configurations should work based on cross-platform design of Docker and Pack CLI, but have not been validated in this workshop preparation.

## Image References

### Validated Immutable Digests

**Builder Image**:
- Tag: paketobuildpacks/builder-jammy-base:latest
- Digest: sha256:705db5d92e795339918f9b907231da211f92580e8dc41fb96116808d3f20e68
- Validation Date: 2026-12-30

**Run Images**:
- Tag: paketobuildpacks/run-jammy-base:latest
- Digest: sha256:12bc955bf102bd75bd89056c8e65591fbd2d3ce477711c421ed05b727c7a613de
- Validation Date: 2026-12-30

- Tag: paketobuildpacks/run-jammy-base:0.1.200
- Digest: sha256:c27c62968d07de8910cc2207320d15f0ac62e69afc98e7b70a0595e5459d8e87
- Validation Date: 2026-12-30

**Note**: Workshop materials use mutable tags for simplicity. For production use, use immutable digests for reproducibility.

## Offline Kit Distribution

### Kit Contents
- sample-app-clean.tar: 152MB (prebuilt application image)
- run-jammy-base-latest.tar: 135MB (original run image)
- run-jammy-base-0.1.200.tar: 114MB (updated run image)
- Total: 401MB

### Distribution Methods

**Option 1: USB Drive** (Recommended for conferences)
- Copy offline-kit directory to USB drives
- Distribute to participants at workshop
- Participants load images from USB drive

**Option 2: HTTP Download**
- Host kit files on workshop server
- Participants download via HTTP
- Suitable for reliable network environments

**Option 3: Network Share**
- Share kit files on local network
- Participants access via network share
- Suitable for on-site workshops with reliable network

**Note**: Do not distribute large container image archives through ordinary Git commits. Use the distribution methods above.

## Known Limitations

1. **Offline Builds Not Feasible**: Go compiler is downloaded during build, not embedded. True offline builds require custom builder or complex caching.

2. **ARM64 Native Support**: Native ARM64 builds require ARM64-specific builder (not covered in this workshop). ARM64 users use emulation which is acceptable for workshop context.

3. **Network Required for Builds**: ~150MB per build for Go compiler download. Pre-cached images reduce but don't eliminate network requirement.

4. **Safe Rebase Requires Compatible Images**: Rebase without --force requires run images with same stack ID. Using incompatible images requires --force.

5. **Disk Space**: Requires ~2GB for images and cache. Participants with limited disk space may need to clean Docker cache.

## Remaining Blockers

1. **ARM64 Native Builder**: Paketo does not provide separate ARM64 builder tags for base builder. Native ARM64 requires custom builder or investigation of full builder.

2. **True Offline Build**: Would require custom builder with embedded Go compiler or complex dependency caching. Not implemented in this workshop.

3. **Multi-Architecture Builder**: No separate ARM64 builder tags found. Multi-architecture support not validated.

## Feedback

To provide feedback on this workshop or report issues, please contact the workshop organizers or submit an issue in the workshop repository.
