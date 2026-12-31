#!/bin/bash
# Cloud Native Buildpacks Workshop - Environment Preparation Script
# This script validates Docker, Pack CLI, and downloads required images

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
BUILDER_IMAGE="paketobuildpacks/builder-jammy-base:latest"
RUN_IMAGE="paketobuildpacks/run-jammy-base:latest"
PACK_MIN_VERSION="0.41.0"

echo "=========================================="
echo "Cloud Native Buildpacks Workshop"
echo "Environment Preparation"
echo "=========================================="
echo ""

# Detect OS and architecture
detect_platform() {
    OS=$(uname -s)
    ARCH=$(uname -m)
    
    echo "Detected Platform:"
    echo "  OS: $OS"
    echo "  Architecture: $ARCH"
    echo ""
    
    if [[ "$OS" == "Darwin" ]]; then
        if [[ "$ARCH" == "arm64" ]]; then
            PLATFORM="macos-arm64"
        else
            PLATFORM="macos-amd64"
        fi
    elif [[ "$OS" == "Linux" ]]; then
        PLATFORM="linux"
    elif [[ "$OS" == "MINGW"* ]] || [[ "$OS" == "MSYS"* ]]; then
        PLATFORM="windows"
        echo -e "${YELLOW}Note: Windows detected via Git Bash/MSYS${NC}"
    else
        echo -e "${RED}Unknown platform: $OS${NC}"
        exit 1
    fi
    
    echo "Platform: $PLATFORM"
    echo ""
}

# Check Docker
check_docker() {
    echo "Checking Docker..."
    
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}✗ Docker not found${NC}"
        echo "Please install Docker Desktop or Docker Engine"
        return 1
    fi
    
    DOCKER_VERSION=$(docker --version)
    echo -e "${GREEN}✓${NC} Docker found: $DOCKER_VERSION"
    
    # Check if Docker daemon is running
    if ! docker info &> /dev/null; then
        echo -e "${RED}✗ Docker daemon is not running${NC}"
        echo "Please start Docker Desktop or Docker Engine"
        return 1
    fi
    
    echo -e "${GREEN}✓${NC} Docker daemon is running"
    echo ""
}

# Check Pack CLI
check_pack() {
    echo "Checking Pack CLI..."
    
    if ! command -v pack &> /dev/null; then
        echo -e "${RED}✗ Pack CLI not found${NC}"
        echo "Please install Pack CLI version $PACK_MIN_VERSION or later"
        echo "See PREPARATION.md for installation instructions"
        return 1
    fi
    
    PACK_VERSION=$(pack --version)
    echo -e "${GREEN}✓${NC} Pack CLI found: $PACK_VERSION"
    
    # Extract version number for comparison
    # Handle various version formats like "0.41.0" or "0.41.0+git-xxx"
    PACK_VERSION_NUM=$(echo $PACK_VERSION | sed 's/[^0-9.].*//g' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' || echo "0.0.0")

    # Simple version comparison (assumes semantic versioning)
    # This works on bash across platforms
    if [ "$PACK_VERSION_NUM" != "0.0.0" ]; then
        # Compare major.minor.patch versions
        MIN_MAJOR=$(echo $PACK_MIN_VERSION | cut -d. -f1)
        MIN_MINOR=$(echo $PACK_MIN_VERSION | cut -d. -f2)
        MIN_PATCH=$(echo $PACK_MIN_VERSION | cut -d. -f3)

        CUR_MAJOR=$(echo $PACK_VERSION_NUM | cut -d. -f1)
        CUR_MINOR=$(echo $PACK_VERSION_NUM | cut -d. -f2)
        CUR_PATCH=$(echo $PACK_VERSION_NUM | cut -d. -f3)

        if [ "$CUR_MAJOR" -lt "$MIN_MAJOR" ] || \
           ([ "$CUR_MAJOR" -eq "$MIN_MAJOR" ] && [ "$CUR_MINOR" -lt "$MIN_MINOR" ]) || \
           ([ "$CUR_MAJOR" -eq "$MIN_MAJOR" ] && [ "$CUR_MINOR" -eq "$MIN_MINOR" ] && [ "$CUR_PATCH" -lt "$MIN_PATCH" ]); then
            echo -e "${RED}✗ Pack CLI version $PACK_VERSION is too old${NC}"
            echo "Minimum required version: $PACK_MIN_VERSION"
            echo "Please upgrade Pack CLI"
            return 1
        fi
    else
        # If version parsing fails, just warn but don't fail
        echo -e "${YELLOW}⚠${NC} Could not parse Pack CLI version, skipping version check"
        echo "Ensure you have version $PACK_MIN_VERSION or later"
    fi
    
    echo -e "${GREEN}✓${NC} Pack CLI version meets minimum requirement ($PACK_MIN_VERSION)"
    echo ""
}

# Download and validate builder image
check_builder_image() {
    echo "Checking builder image: $BUILDER_IMAGE"
    
    if docker image inspect "$BUILDER_IMAGE" &> /dev/null; then
        echo -e "${GREEN}✓${NC} Builder image already present"
    else
        echo "Pulling builder image (this may take a few minutes)..."
        if docker pull "$BUILDER_IMAGE"; then
            echo -e "${GREEN}✓${NC} Builder image downloaded successfully"
        else
            echo -e "${RED}✗ Failed to pull builder image${NC}"
            echo "Please check your network connection"
            return 1
        fi
    fi
    
    # Validate image
    if docker image inspect "$BUILDER_IMAGE" &> /dev/null; then
        echo -e "${GREEN}✓${NC} Builder image validated"
    else
        echo -e "${RED}✗ Builder image validation failed${NC}"
        return 1
    fi
    
    echo ""
}

# Download and validate run image
check_run_image() {
    echo "Checking run image: $RUN_IMAGE"
    
    if docker image inspect "$RUN_IMAGE" &> /dev/null; then
        echo -e "${GREEN}✓${NC} Run image already present"
    else
        echo "Pulling run image (this may take a few minutes)..."
        if docker pull "$RUN_IMAGE"; then
            echo -e "${GREEN}✓${NC} Run image downloaded successfully"
        else
            echo -e "${RED}✗ Failed to pull run image${NC}"
            echo "Please check your network connection"
            return 1
        fi
    fi
    
    # Validate image
    if docker image inspect "$RUN_IMAGE" &> /dev/null; then
        echo -e "${GREEN}✓${NC} Run image validated"
    else
        echo -e "${RED}✗ Run image validation failed${NC}"
        return 1
    fi
    
    echo ""
}

# Report overall readiness
report_readiness() {
    echo "=========================================="
    echo "Environment Readiness Report"
    echo "=========================================="
    echo ""
    
    if [[ $DOCKER_OK -eq 1 && $PACK_OK -eq 1 && $BUILDER_OK -eq 1 && $RUN_OK -eq 1 ]]; then
        echo -e "${GREEN}✓${NC} Environment is READY for the workshop!"
        echo ""
        echo "Next steps:"
        echo "1. Review WORKSHOP.md"
        echo "2. Attend the workshop"
        echo ""
        return 0
    else
        echo -e "${RED}✗${NC} Environment is NOT ready"
        echo ""
        echo "Please resolve the issues above before attending the workshop"
        echo "See PREPARATION.md for troubleshooting"
        echo ""
        return 1
    fi
}

# Main execution
main() {
    DOCKER_OK=0
    PACK_OK=0
    BUILDER_OK=0
    RUN_OK=0
    
    detect_platform
    
    if check_docker; then
        DOCKER_OK=1
    fi
    
    if check_pack; then
        PACK_OK=1
    fi
    
    if [[ $DOCKER_OK -eq 1 ]]; then
        if check_builder_image; then
            BUILDER_OK=1
        fi
        
        if check_run_image; then
            RUN_OK=1
        fi
    fi
    
    report_readiness
}

# Run main function
main
