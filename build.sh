#!/bin/bash

# Custom build script for waltid-ssikit
set -e  # Exit on any error

COMMIT=$(git rev-parse HEAD)

mkdir repos
cd repos 

echo "Cloning repo waltid-sd-jwt"
git clone git@ssh.dev.azure.com:v3/Dataspace4Health/DS4H/waltid-sd-jwt
cd waltid-sd-jwt
git checkout main
echo "Build waltid-sd-jwt"
./gradlew publishToMavenLocal
cd ..

echo "Cloning repo waltid-servicematrix"
git clone git@ssh.dev.azure.com:v3/Dataspace4Health/DS4H/waltid-servicematrix
cd waltid-servicematrix
git checkout main
echo "Build waltid-servicematrix"
./gradlew publishToMavenLocal
cd ..

echo "Cloning repo waltid-ssikit"
git clone git@ssh.dev.azure.com:v3/Dataspace4Health/DS4H/waltid-ssikit
cd waltid-ssikit
git checkout $COMMIT
echo "Build waltid-ssikit"
./gradlew -i clean installDist -x test
cd ..

cd ..
mkdir -p ./build/install/waltid-ssikit
cp -r ./repos/waltid-ssikit/build/install/waltid-ssikit ./build/install/waltid-ssikit
rm -rf ./repos