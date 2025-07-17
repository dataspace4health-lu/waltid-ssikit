#!/bin/bash

# Custom build script for waltid-ssikit
set -e  # Exit on any error

echo "Starting custom build for waltid-ssikit..."

# Make gradlew executable (in case it's not)
chmod +x ./gradlew

# Clean previous builds
echo "Cleaning previous builds..."
./gradlew clean

# Build the application and create distribution
echo "Building application and creating distribution..."
./gradlew installDist

# Verify that the build artifacts exist
if [ ! -d "./build/install/waltid-ssikit" ]; then
    echo "ERROR: Build failed - distribution directory not found!"
    exit 1
fi

echo "Build completed successfully!"
echo "Build artifacts available at: ./build/install/waltid-ssikit"
