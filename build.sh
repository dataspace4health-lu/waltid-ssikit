#!/bin/bash

# Custom build script for waltid-ssikit
set -e  # Exit on any error

# Default values
GIT_HOST="https://dev.azure.com/Dataspace4Health/DS4H/_git"

# Parse arguments
while [[ $# -ge 0 &&  $# -lt 3 ]]; do
  case "$1" in
    "")
      ;&
    --http)
      if [[ -n "$2" && "$2" != --* ]]; then
        GIT_TOKEN=$2
      else
        read -sp "Password for '$GIT_HOST': " GIT_TOKEN
        echo
      fi

      GIT_HOST="${GIT_HOST/https:\/\//https:\/\/$GIT_TOKEN@}"
      break
      ;;
    --ssh)
      if [[ -n "$2" && "$2" != --* ]]; then
        GIT_TOKEN=$2
      else
        echo "The SSH connection need the key path."
        exit 1
      fi

      export GIT_SSH_COMMAND="ssh -i $GIT_TOKEN -o StrictHostKeyChecking=accept-new"
      GIT_HOST="git@ssh.dev.azure.com:v3/Dataspace4Health/DS4H"
      break
      ;;
    --help)
      echo "Usage: $0 [--http|--ssh]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

get_dependency_version() {
  dep_name=$1
  version=$(grep $dep_name build.gradle.kts | sed "s/implementation(\"$dep_name:\(.*\)\")/\1/")
  echo $version
}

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
./build.sh $1 $2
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
./build.sh $1 $2
mvn install:install-file -Dfile=build/libs/WaltID-ServiceMatrix-$SERVICE_MATRIX_VERSION.jar -DgroupId=id.walt.servicematrix -DartifactId=WaltID-ServiceMatrix -Dversion=$SERVICE_MATRIX_VERSION -Dpackaging=jar -DlocalRepositoryPath=../../.m2/repository
cd ..

cd ..
rm -rf ./repos

echo "Build waltid-ssikit"
./gradlew -i clean installDist -x test