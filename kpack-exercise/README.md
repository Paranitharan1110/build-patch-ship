# kpack Automated Maintenance Exercise

**Status**: Optional Advanced Exercise (Instructor-Led)

This directory contains materials for an optional instructor-led demonstration of kpack automated image maintenance. This is NOT a participant prerequisite.

## Prerequisites

- Kind 0.20.0
- Kubernetes 1.29.2
- kpack 0.13.4
- Docker Hub account with authentication

## Demonstration Overview

This exercise demonstrates how kpack automatically maintains application images when a shared run image is updated, using REBASE operations instead of full rebuilds.

## Configuration Placeholders

The Kubernetes manifests in this directory use placeholder values that must be replaced before use:

- `<REGISTRY>` - Your container registry (e.g., index.docker.io, ghcr.io)
- `<NAMESPACE>` - Your Docker Hub or registry namespace
- `<IMAGE_NAME>` - Name for the application images
- `<TAG>` - Tag for the images (e.g., workshop, latest)
- `<BUILDER_NAME>` - Name for the builder
- `<GIT_REPO_URL>` - URL to your application source repository
- `<GIT_REVISION>` - Git branch or revision to build

Replace these placeholders with your actual values before applying the manifests.

## Quick Start

1. Replace placeholders in all YAML files
2. Set up authentication (see AUTHENTICATION-RESOLUTION.md)
3. Apply ClusterStack, ClusterStore, and ClusterBuilder
4. Build two application images
5. Update the shared run image
6. Observe automatic reconciliation (REBASE)
7. Verify layer preservation

## Files

- `clusterstack-original.yaml` - ClusterStack with pinned run image digest
- `clusterstore.yaml` - ClusterStore with Paketo buildpack
- `clusterbuilder.yaml` - Builder configuration
- `image-app1.yaml` - Application 1 Image resource
- `image-app2.yaml` - Application 2 Image resource
- `kind-config.yaml` - Kind cluster configuration
- `AUTHENTICATION-RESOLUTION.md` - Authentication setup guide
- `RESET-PROCEDURE.md` - Reset and repeat procedure
- `VALIDATION-REPORT.md` - Validation results and execution evidence

## Execution Results

**Status**: VALIDATED ✓

- Full build: ~11 minutes
- Rebase: 13 seconds (50x faster)
- Both applications reconciled automatically
- Application layers preserved

## Tested Configurations

- **Tested**: macOS (ARM64) with Kind, Kubernetes 1.29.2, kpack 0.13.4
- **Untested**: Windows, Linux, native ARM64 hardware

## Notes

This is an instructor-only demonstration. Participants should not attempt this during the main workshop without proper Kubernetes and kpack setup.

For the participant workshop, focus on the Pack CLI workflow in the main directory.
