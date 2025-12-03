# Multi-platform Dockerfile for testing on different platforms and architectures
# Base image from alternative container registry (quay.io)
FROM quay.io/projectquay/golang:latest

# Set working directory
WORKDIR /app

# Copy source code
COPY . .

# Build arguments for platform and architecture
ARG TARGETPLATFORM
ARG BUILDPLATFORM
ARG TARGETOS=linux
ARG TARGETARCH=amd64

# Set environment variables based on target platform
ENV GOOS=${TARGETOS}
ENV GOARCH=${TARGETARCH}

# Build the application with cross-compilation support
# The binary will be built for the target platform specified via build args
# For Windows, add .exe extension
RUN if [ "$TARGETOS" = "windows" ]; then \
        go build -o /app/app.exe .; \
    else \
        go build -o /app/app .; \
    fi

# Save target platform info for runtime
RUN echo "${TARGETOS}" > /app/target_os && \
    echo "${TARGETARCH}" > /app/target_arch

# Create entrypoint script to handle different platforms
RUN echo '#!/bin/sh\nTARGET_OS=$(cat /app/target_os)\nif [ "$TARGET_OS" = "linux" ]; then\n    exec /app/app\nelif [ "$TARGET_OS" = "windows" ]; then\n    echo "Binary built for $(cat /app/target_os)/$(cat /app/target_arch)"\n    echo "Binary location: /app/app.exe"\n    exec /bin/sh\nelse\n    echo "Binary built for $(cat /app/target_os)/$(cat /app/target_arch)"\n    echo "Binary location: /app/app"\n    exec /bin/sh\nfi' > /app/entrypoint.sh && \
    chmod +x /app/entrypoint.sh

# Default command
CMD ["/app/entrypoint.sh"]

