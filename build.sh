#!/bin/bash

# Custom build script for waltid-ssikit
set -e  # Exit on any error

# Default value for the hash variable
GIT_HOST="https://dev.azure.com/Dataspace4Health/DS4H/_git"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --ssh)
      SSH=true
      GIT_HOST="git@ssh.dev.azure.com:v3/Dataspace4Health/DS4H"
      shift 1
      ;;
    --help)
      echo "Usage: $0 [--ssh]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

# Use the ssh
if [[ -n $SSH ]]; then
  echo "Using ssh"
else
  read -sp "Password for '$GIT_HOST': " token
  echo
  GIT_HOST="${GIT_HOST/https:\/\//https:\/\/$token@}"
fi

get_dependency_version() {
  dep_name=$1
  version=$(grep $dep_name build.gradle.kts | sed "s/implementation(\"$dep_name:\(.*\)\")/\1/")
  echo $version
}

COMMIT=$(git rev-parse HEAD)
SD_JWT_VERSION=$(get_dependency_version "id.walt:waltid-sd-jwt-jvm")
SERVICE_MATRIX_VERSION=$(get_dependency_version "id.walt.servicematrix:WaltID-ServiceMatrix")

rm -rf repos
mkdir -p repos
mkdir -p .m2/repository
cd repos 

# echo "Cloning repo waltid-sd-jwt"
git clone $GIT_HOST/waltid-sd-jwt
cd waltid-sd-jwt
# Check if the tag exists
if git rev-parse "refs/tags/$SD_JWT_VERSION" >/dev/null 2>&1; then
    echo "Tag '$SD_JWT_VERSION' exists. Checking out..."
    git checkout "$SD_JWT_VERSION"
fi

echo "Build waltid-sd-jwt"
./gradlew assemble
mvn install:install-file -Dfile=build/libs/waltid-sd-jwt-jvm-$SD_JWT_VERSION.jar -DgroupId=id.walt -DartifactId=waltid-sd-jwt-jvm -Dversion=$SD_JWT_VERSION -Dpackaging=jar -DlocalRepositoryPath=../../.m2/repository
cd ..

echo "Cloning repo waltid-servicematrix"
git clone $GIT_HOST/waltid-servicematrix
cd waltid-servicematrix
# Check if the tag exists
if git rev-parse "refs/tags/$SERVICE_MATRIX_VERSION" >/dev/null 2>&1; then
    echo "Tag '$SERVICE_MATRIX_VERSION' exists. Checking out..."
    git checkout "$SERVICE_MATRIX_VERSION"
fi
echo "Build waltid-servicematrix"
./gradlew assemble
mvn install:install-file -Dfile=build/libs/WaltID-ServiceMatrix-$SERVICE_MATRIX_VERSION.jar -DgroupId=id.walt -DartifactId=WaltID-ServiceMatrix -Dversion=$SERVICE_MATRIX_VERSION -Dpackaging=jar -DlocalRepositoryPath=../../.m2/repository
cd ..

# mkdir -p waltid-ssikit
# find ../ -mindepth 1 -maxdepth 1 ! -name 'repos' -exec cp -r {} waltid-ssikit/ \;
# cd waltid-ssikit
# echo "Build waltid-ssikit"
# ./gradlew -i clean installDist -x test
# mkdir -p ../../build/install
# cp -r ./build/install/waltid-ssikit ../../build/install
# cd ..

cd ..
rm -rf ./repos

# echo "Build waltid-ssikit"
./gradlew -i clean installDist -x test
