# Build, Patch, Ship Workshop v1.0.0

DevCarnival 2027 - Cloud Native Buildpacks Workshop

These are the historical v1.0.0 release notes. For the current preparation
instructions use [PREPARATION.md](PREPARATION.md); for subsequent macOS,
Linux and Windows test evidence use
[PREPARATION-VALIDATION.md](PREPARATION-VALIDATION.md).
The [v1.0.1 release](https://github.com/Paranitharan1110/build-patch-ship/releases/tag/v1.0.1-devcarnival-2027)
documents the corrected source download. The offline kit remains hosted in
[v1.0.0](https://github.com/Paranitharan1110/build-patch-ship/releases/tag/v1.0.0-devcarnival-2027).

## Overview

This release contains the complete workshop materials for the Build, Patch, Ship workshop at DevCarnival 2027. Participants learn how to build container images without Dockerfiles using Cloud Native Buildpacks, and how to safely update base OS layers using rebase workflows.

## What's Included

### Participant Materials
- **WORKSHOP.md** - Complete 85-minute hands-on guide with three delivery plans
- **PREPARATION.md** - Platform-specific setup instructions
- **REFERENCES.md** - Command cheat sheet, troubleshooting guide, and further reading
- **sample-app/** - Simple Go HTTP server for hands-on exercises
- **scripts/prepare.sh** - Automated environment preparation script

### Instructor Materials
- **kpack-exercise/** - Optional advanced demonstration of automated image maintenance
  - Kubernetes manifests for kpack setup
  - Authentication configuration guide
  - Reset and repeat procedure
  - Validation report with execution evidence

### Offline Kit
- **AMD64 rebase kit** - Pre-cached Paketo run images for offline workshops
- SHA256 checksums for verification

## Features

- **Plan A (Full Hands-On)**: Complete Pack CLI workflow with network connectivity
- **Plan B (Offline Rebase)**: Fallback path for network-constrained environments
- **Plan C (Demo-Only)**: Instructor-led demonstration option

## Tested Configurations

- **Tested**: macOS (ARM64) with Docker Desktop, Pack CLI 0.41.0
- **Untested for v1.0.0**: Windows (WSL2), Linux, native ARM64 application builds

## Prerequisites for Participants

- Docker (20.10.x or later)
- Pack CLI (0.41.0 or later)

## Optional kpack Exercise

For platform engineers interested in automated image maintenance, see the kpack-exercise/ directory. This requires:
- Kind 0.20.0
- Kubernetes 1.29.2
- kpack 0.13.4
- Docker Hub account with authentication

## License

MIT License - See LICENSE file for details

## Getting Started

1. Clone or download this repository
2. See PREPARATION.md for environment setup
3. Follow WORKSHOP.md for the hands-on exercises
4. If network is unavailable, download the offline kit from this release

## Support

For issues or questions, please open an issue on GitHub.

## Acknowledgments

Built with Paketo Buildpacks and Cloud Native Buildpacks.
