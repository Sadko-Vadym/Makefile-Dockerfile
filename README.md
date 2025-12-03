# Multi-Platform Build and Test Setup

This repository contains Makefile and Dockerfile for building and testing code on different platforms and architectures (Linux, ARM, macOS, Windows).

## Requirements

- Docker installed and running
- Make utility
- Go source code in the repository

## Base Image

The Dockerfile uses `quay.io/projectquay/golang:latest` as the base image (alternative container registry to avoid Docker Hub licensing issues).

## Usage

### Build for Host Platform

Build Docker image for the current host platform/architecture:

```bash
make image
```

### Build for Specific Platforms

Build for Linux amd64:
```bash
make linux
```

Build for Linux ARM64:
```bash
make arm
```

Build for macOS ARM64:
```bash
make macos
```

Build for Windows amd64:
```bash
make windows
```

### Clean Up

Remove Docker images:
```bash
make clean
```

### Help

Show available commands:
```bash
make help
```

## Notes

- The Makefile uses standard `docker build` (without buildx) as specified
- For macOS and Windows targets, the binary is cross-compiled inside a Linux container
- The binary for macOS ARM64 is built natively without Qemu or Rosetta
- The binary for Windows is built natively without emulation
- Docker images are tagged with platform-specific names (e.g., `test-app:linux-amd64`)

## Repository

Files are available at: https://github.com/Sadko-Vadym/Makefile-Dockerfile

