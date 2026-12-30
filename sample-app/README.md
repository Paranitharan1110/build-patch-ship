# Cloud Native Buildpacks Sample Application

A minimal HTTP server implemented in Go using only the standard library.

## Description

This is a simple HTTP server that responds with "Hello from Cloud Native Buildpacks!" on the root endpoint. It is designed as a sample application for demonstrating Cloud Native Buildpacks container image building without Dockerfiles.

## Features

- Single HTTP endpoint at `/`
- Configurable port via `PORT` environment variable (defaults to 8080)
- No third-party dependencies - uses only Go standard library
- Fast compilation (~10 seconds on representative hardware)

## Requirements

- Go 1.16 or later (for building locally)
- Docker (for running containerized version)
- Pack CLI (for building with Cloud Native Buildpacks)

## Local Development

### Run directly with Go:

```bash
go run main.go
```

### Build binary:

```bash
go build main.go
./main
```

### Test:

```bash
curl http://localhost:8080
```

Expected response:
```
Hello from Cloud Native Buildpacks!
```

## Container Build with Cloud Native Buildpacks

```bash
pack build sample-app --builder paketobuildpacks/builder-jammy-base
```

## Container Run

```bash
docker run -p 8080:8080 sample-app
```

## Environment Variables

- `PORT`: HTTP port to listen on (default: 8080)

## Dependencies

This application has no external dependencies beyond the Go standard library:
- `net/http` - HTTP server
- `fmt` - String formatting
- `log` - Logging
- `os` - Environment variable access

## Go Module

This application includes a `go.mod` file for the Cloud Native Buildpacks build workflow. The module is named `sample-app` and has no external dependencies.
