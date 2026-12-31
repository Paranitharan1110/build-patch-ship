# Build, Patch, Ship Workshop - Publication Report

## Publication Status: COMPLETE ✓

The Build, Patch, Ship workshop has been successfully published to GitHub for DevCarnival 2027.

## Repository Details

**Repository**: https://github.com/Paranitharan1110/build-patch-ship
**Visibility**: Public
**License**: MIT
**Topics**: cloud-native-buildpacks, buildpacks, paketo, kpack, platform-engineering, container-security, kubernetes, workshop, devcarnival

## Release Details

**Latest Release**: v1.0.1-devcarnival-2027
**Release URL**: https://github.com/Paranitharan1110/build-patch-ship/releases/tag/v1.0.1-devcarnival-2027

**Previous Release**: v1.0.0-devcarnival-2027
**Release URL**: https://github.com/Paranitharan1110/build-patch-ship/releases/tag/v1.0.0-devcarnival-2027

## Release Assets

### v1.0.1 Patch Release (Cross-Platform Compatibility)

**Release URL**: https://github.com/Paranitharan1110/build-patch-ship/releases/tag/v1.0.1-devcarnival-2027

The v1.0.1 tag was published before the final portability review. Its tag is
preserved. Use current `main` or the release's
[corrected portability source ZIP](https://github.com/Paranitharan1110/build-patch-ship/releases/download/v1.0.1-devcarnival-2027/build-patch-ship-v1.0.1-portability-fix.zip)
with [its checksum](https://github.com/Paranitharan1110/build-patch-ship/releases/download/v1.0.1-devcarnival-2027/portability-fix-sha256.txt).
GitHub's automatic “Source code” downloads still reflect the original tag.
The release notes identify the corrective commit.

**Changes**:
- Removed jq and numfmt dependencies from prepare.sh
- Fixed version comparison for cross-platform compatibility
- Added Windows WSL2, Git Bash, and PowerShell setup instructions
- Added tested vs untested platform configurations
- Updated README with cross-platform compatibility notes

**Offline Kit**: Reused from v1.0.0 (unchanged)

### Workshop Source
The repository contains all workshop materials:
- WORKSHOP.md - Complete hands-on guide (85 minutes)
- PREPARATION.md - Platform-specific setup instructions
- REFERENCES.md - Command cheat sheet and troubleshooting
- sample-app/ - Go HTTP server for exercises
- scripts/prepare.sh - Automated preparation script (now cross-platform)
- kpack-exercise/ - Optional instructor-led demonstration

### Offline Kit
**Download URL**: https://github.com/Paranitharan1110/build-patch-ship/releases/download/v1.0.0-devcarnival-2027/build-patch-ship-offline-kit-amd64.tar.gz

**SHA256 Checksum**: `21fb33f02f25d83f07847a588460628c29b717050d59c58179ab94c7ccc7e9e5`

**Verification**:
```bash
# Download the offline kit
curl -L -o build-patch-ship-offline-kit-amd64.tar.gz https://github.com/Paranitharan1110/build-patch-ship/releases/download/v1.0.0-devcarnival-2027/build-patch-ship-offline-kit-amd64.tar.gz

# Verify the checksum
shasum -a 256 build-patch-ship-offline-kit-amd64.tar.gz
# Expected: 21fb33f02f25d83f07847a588460628c29b717050d59c58179ab94c7ccc7e9e5
```

**Checksums File**: https://github.com/Paranitharan1110/build-patch-ship/releases/download/v1.0.0-devcarnival-2027/sha256-checksums.txt

## Key URLs

### Entry Points
1. **Before the workshop**: https://github.com/Paranitharan1110/build-patch-ship/blob/main/PREPARATION.md
2. **During the workshop**: https://github.com/Paranitharan1110/build-patch-ship/blob/main/WORKSHOP.md
3. **After the workshop**: https://github.com/Paranitharan1110/build-patch-ship/blob/main/REFERENCES.md

### Repository Navigation
- **Repository**: https://github.com/Paranitharan1110/build-patch-ship
- **README**: https://github.com/Paranitharan1110/build-patch-ship/blob/main/README.md
- **Sample App**: https://github.com/Paranitharan1110/build-patch-ship/tree/main/sample-app
- **kpack Exercise**: https://github.com/Paranitharan1110/build-patch-ship/tree/main/kpack-exercise

## Publication Verification

### ✓ Cross-Platform Compatibility
- Preparation passed on macOS with only Docker, Pack and uname on PATH
- Version comparison uses Bash 3.2 built-ins and fails on unverifiable versions
- Linux container regression tests passed with fake CLIs
- Windows WSL2 setup documented
- Windows Git Bash setup documented (alternative)
- Windows PowerShell manual setup documented
- Windows Server 2022 Git Bash/native Pack checks passed with Docker simulated
- Windows Desktop/WSL2 full workflow and Intel Mac execution remain untested
- Exact scope and results: [PREPARATION-VALIDATION.md](PREPARATION-VALIDATION.md)

### ✓ Repository Accessibility
- Repository is public and accessible without authentication
- README displays correctly
- All files are accessible

### ✓ Release Assets
- Offline kit uploaded successfully
- SHA256 checksums uploaded successfully
- Release notes published

### ✓ Repository Topics
Topics added:
- cloud-native-buildpacks
- buildpacks
- paketo
- kpack
- platform-engineering
- container-security
- kubernetes
- workshop
- devcarnival

### ✓ Security Review
- No credentials exposed in repository
- All placeholders used in kpack manifests
- .gitignore excludes sensitive files
- No proprietary information included

### ✓ Participant Experience
- Clear three entry points (before, during, after)
- Prerequisites limited to Docker and Pack CLI
- Git is optional
- Offline kit available for network-constrained environments
- kpack clearly marked as optional advanced exercise

## Tested Configurations

**Tested**:
- Preparation on macOS ARM64 with Docker 29.10.1 and Pack 0.41.0
- Linux ARM64 container shell regression tests with fake Docker/Pack commands
- Windows Server 2022 Git Bash regression and native Pack checks
  ([run evidence](https://github.com/Paranitharan1110/build-patch-ship/actions/runs/52933360440));
  preparation used simulated Docker responses

**Untested**:
- Windows 10/11, WSL2 and Docker Desktop build/rebase; complete PowerShell workshop
- macOS Intel and complete Linux participant environments for this patch
- Native ARM64 application builds
- Other container runtimes (Podman, containerd)

## Workshop Delivery Plans

### Plan A: Full Hands-On (Network Available)
- Participants follow WORKSHOP.md
- Build with Pack CLI using network
- Full hands-on experience

### Plan B: Offline Rebase (Network Unavailable)
- Download offline kit from release
- Verify SHA256 checksum
- Follow offline instructions in WORKSHOP.md

### Plan C: Demo-Only (Instructor-Led)
- Instructor demonstrates workflow
- Participants observe
- Q&A and discussion

## Technical Implementation Status

**Status**: FROZEN

All component versions, manifests, and configurations are frozen. The workshop is ready for delivery at DevCarnival 2027.

## Next Steps for Workshop Delivery

1. **Before Workshop**:
   - Share repository URL with participants
   - Participants review PREPARATION.md
   - Participants run prepare.sh script

2. **During Workshop**:
   - Follow WORKSHOP.md guide
   - Use Plan A (network) or Plan B (offline) based on connectivity
   - Optional kpack demonstration for platform engineers

3. **After Workshop**:
   - Participants explore REFERENCES.md
   - Access kpack-exercise/ for advanced topics
   - Provide feedback via GitHub issues

## Support

For workshop issues or questions, participants can open an issue at:
https://github.com/Paranitharan1110/build-patch-ship/issues

## Acknowledgments

Built with Paketo Buildpacks and Cloud Native Buildpacks.

---
Publication Date: December 31, 2026
DevCarnival 2027
