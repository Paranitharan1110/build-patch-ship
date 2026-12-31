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

The earlier workshop ran on macOS Apple Silicon using AMD64 container images.
See [preparation validation results](PREPARATION-VALIDATION.md) for the exact
tests performed for the portability patch.

Windows Server 2022 Git Bash regression checks and native Pack execution
[passed](https://github.com/Paranitharan1110/build-patch-ship/actions/runs/52933360440);
Docker was simulated in that preparation test. Windows 10/11, WSL2 and Docker
Desktop's full build/rebase workflow remain untested, as does macOS Intel.
WSL2 is the recommended Windows setup; PowerShell uses manual commands.
Native ARM64 application builds and alternative runtimes are outside the
validated workflow. See [PREPARATION.md](PREPARATION.md) for instructions.

## Optional: kpack Exploration

For platform engineers interested in automated image maintenance, see the [kpack-exercise/](kpack-exercise/) directory for instructor-led demonstration materials.

## License

[MIT License](LICENSE)

## Contributing

This is a workshop repository. For issues or questions, please open an issue on GitHub.
