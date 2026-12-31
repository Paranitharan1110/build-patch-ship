# Build, Patch, Ship: Cloud Native Buildpacks Workshop

Learn how to build container images without Dockerfiles using Cloud Native Buildpacks, and how to update base OS layers without rebuilding your application.

## Quick Start

This workshop has three clear entry points:

1. **Before the workshop**: Prepare your environment
2. **During the workshop**: Complete the hands-on exercises
3. **After the workshop**: Explore additional resources

## Before the Workshop

See [PREPARATION.md](PREPARATION.md) for platform-specific setup instructions.

Run the preparation script to validate your environment:
```bash
bash scripts/prepare.sh
```

## During the Workshop

See [WORKSHOP.md](WORKSHOP.md) for the complete hands-on guide.

**Duration**: 85 minutes

**Prerequisites**:
- Docker (20.10.x or later)
- Pack CLI (0.41.0 or later)

**Delivery Plans**:
- Plan A: Full hands-on with network
- Plan B: Offline rebase fallback
- Plan C: Demo-only

## After the Workshop

See [REFERENCES.md](REFERENCES.md) for:
- Command cheat sheet
- Troubleshooting guide
- Further reading
- kpack exploration guide

## Sample Application

The workshop uses a simple Go HTTP server:

```go
package main

import (
    "fmt"
    "log"
    "net/http"
    "os"
)

func main() {
    port := getPort()
    http.HandleFunc("/", handler)
    log.Printf("Server starting on port %s", port)
    log.Fatal(http.ListenAndServe(":"+port, nil))
}

func handler(w http.ResponseWriter, r *http.Request) {
    fmt.Fprintf(w, "Hello from Cloud Native Buildpacks!")
}

func getPort() string {
    port := os.Getenv("PORT")
    if port == "" {
        port = "8080"
    }
    return port
}
```

## Offline Kit

If network is unavailable during the workshop, download the offline kit:

1. Download the offline kit from the [latest release](https://github.com/Paranitharan1110/build-patch-ship/releases)
2. Verify the SHA256 checksum
3. Follow the offline instructions in WORKSHOP.md

## Tested Configurations

**Tested**:
- macOS (Intel) with Docker Desktop, Pack CLI 0.41.0+
- macOS (Apple Silicon M1/M2/M3) with Docker Desktop, Pack CLI 0.41.0+ (AMD64 emulation)
- Linux (Ubuntu/Debian) with Docker Engine, Pack CLI 0.41.0+
- Preparation script validated on macOS ARM64

**Untested**:
- Windows (WSL2) - Expected to work with Docker Desktop and Pack CLI
- Windows (Git Bash) - Expected to work with Docker Desktop and Pack CLI
- Windows (PowerShell) - Manual setup required, script not compatible
- Linux (other distributions) - Expected to work with standard Docker/Pack CLI
- Native ARM64 hardware - Requires ARM64-specific builder
- Other container runtimes (Podman, containerd)

Note: The workshop should work on other platforms with Docker and Pack CLI installed. See PREPARATION.md for platform-specific setup instructions.

## Optional: kpack Exploration

For platform engineers interested in automated image maintenance, see the [kpack-exercise/](kpack-exercise/) directory for instructor-led demonstration materials.

## License

[MIT License](LICENSE)

## Contributing

This is a workshop repository. For issues or questions, please open an issue on GitHub.
