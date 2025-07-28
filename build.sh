#!/bin/bash

# Custom build script for waltid-ssikit
set -e  # Exit on any error

# echo "Starting custom build for waltid-ssikit..."

# # Make gradlew executable (in case it's not)
# chmod +x ./gradlew

# # Backup original settings.gradle.kts and create a temporary one without includeBuild
# echo "Creating temporary settings.gradle.kts without includeBuild statements..."
# cp settings.gradle.kts settings.gradle.kts.backup
# echo 'rootProject.name = "waltid-ssikit"' > settings.gradle.kts

# # Clean previous builds
# echo "Cleaning previous builds..."
# ./gradlew clean

# # Build the application and create distribution
# echo "Building application and creating distribution..."
# ./gradlew installDist

# # Restore original settings.gradle.kts
# echo "Restoring original settings.gradle.kts..."
# mv settings.gradle.kts.backup settings.gradle.kts

# # Verify that the build artifacts exist
# if [ ! -d "./build/install/waltid-ssikit" ]; then
#     echo "ERROR: Build failed - distribution directory not found!"
#     exit 1
# fi

# echo "Build completed successfully!"
# echo "Build artifacts available at: ./build/install/waltid-ssikit"

pwd
ls -al

mkdir repos
cd repos 

git clone git@ssh.dev.azure.com:v3/Dataspace4Health/DS4H/waltid-sd-jwt
cd waltid-sd-jwt
git checkout main
./gradlew publishToMavenLocal
cd ..

git clone git@ssh.dev.azure.com:v3/Dataspace4Health/DS4H/waltid-servicematrix
cd waltid-servicematrix
git checkout main 
./gradlew publishToMavenLocal
cd ..

COMMIT=$(git rev-parse HEAD)
git clone git@ssh.dev.azure.com:v3/Dataspace4Health/DS4H/waltid-ssikit
cd waltid-ssikit
git checkout $COMMIT
./gradlew -i clean installDist -x test
cd ..

cd ..

cp -r ./repos/waltid-ssikit/build/install/waltid-ssikit /appbuild/build/install/waltid-ssikit
cp ./repos/waltid-ssikit/service-matrix.properties /appbuild/service-matrix.properties
cp -r ./repos/waltid-ssikit/config /appbuild/config