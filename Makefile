# Makefile for building and testing on different platforms and architectures
# Image name and tag
IMAGE_NAME := test-app
IMAGE_TAG := latest

# Detect current platform
UNAME_S := $(shell uname -s)
UNAME_M := $(shell uname -m)

# Set platform based on host OS
ifeq ($(UNAME_S),Linux)
    HOST_PLATFORM := linux
    ifeq ($(UNAME_M),aarch64)
        HOST_ARCH := arm64
    else ifeq ($(UNAME_M),arm64)
        HOST_ARCH := arm64
    else
        HOST_ARCH := amd64
    endif
else ifeq ($(UNAME_S),Darwin)
    HOST_PLATFORM := darwin
    ifeq ($(UNAME_M),arm64)
        HOST_ARCH := arm64
    else
        HOST_ARCH := amd64
    endif
else ifeq ($(OS),Windows_NT)
    HOST_PLATFORM := windows
    HOST_ARCH := amd64
else
    HOST_PLATFORM := linux
    HOST_ARCH := amd64
endif

# Build image for host platform/architecture
# Uses standard docker build without buildx
.PHONY: image
image:
	@echo "Building Docker image for host platform: $(HOST_PLATFORM)/$(HOST_ARCH)"
	docker build \
		--build-arg TARGETPLATFORM=$(HOST_PLATFORM)/$(HOST_ARCH) \
		--build-arg TARGETOS=$(HOST_PLATFORM) \
		--build-arg TARGETARCH=$(HOST_ARCH) \
		-t $(IMAGE_NAME):$(IMAGE_TAG) \
		.

# Build for Linux amd64
.PHONY: linux
linux:
	@echo "Building for Linux amd64"
	docker build \
		--build-arg TARGETPLATFORM=linux/amd64 \
		--build-arg TARGETOS=linux \
		--build-arg TARGETARCH=amd64 \
		-t $(IMAGE_NAME):linux-amd64 \
		.

# Build for Linux ARM64
.PHONY: arm
arm:
	@echo "Building for Linux ARM64"
	docker build \
		--build-arg TARGETPLATFORM=linux/arm64 \
		--build-arg TARGETOS=linux \
		--build-arg TARGETARCH=arm64 \
		-t $(IMAGE_NAME):linux-arm64 \
		.

# Build for macOS ARM64 (Darwin arm64)
# Cross-compiles Go binary for macOS ARM64 inside Linux container
.PHONY: macos
macos:
	@echo "Building for macOS ARM64"
	docker build \
		--build-arg TARGETPLATFORM=darwin/arm64 \
		--build-arg TARGETOS=darwin \
		--build-arg TARGETARCH=arm64 \
		-t $(IMAGE_NAME):darwin-arm64 \
		.

# Build for Windows amd64
# Cross-compiles Go binary for Windows amd64 inside Linux container
.PHONY: windows
windows:
	@echo "Building for Windows amd64"
	docker build \
		--build-arg TARGETPLATFORM=windows/amd64 \
		--build-arg TARGETOS=windows \
		--build-arg TARGETARCH=amd64 \
		-t $(IMAGE_NAME):windows-amd64 \
		.

# Clean: remove Docker image
.PHONY: clean
clean:
	@echo "Removing Docker image: $(IMAGE_NAME):$(IMAGE_TAG)"
	-docker rmi $(IMAGE_NAME):$(IMAGE_TAG)
	-docker rmi $(IMAGE_NAME):linux-amd64
	-docker rmi $(IMAGE_NAME):linux-arm64
	-docker rmi $(IMAGE_NAME):darwin-arm64
	-docker rmi $(IMAGE_NAME):windows-amd64

# Help target
.PHONY: help
help:
	@echo "Available targets:"
	@echo "  make image    - Build Docker image for host platform/architecture"
	@echo "  make linux    - Build for Linux amd64"
	@echo "  make arm      - Build for Linux ARM64"
	@echo "  make macos    - Build for macOS ARM64"
	@echo "  make windows  - Build for Windows amd64"
	@echo "  make clean    - Remove Docker images"
	@echo "  make help     - Show this help message"

