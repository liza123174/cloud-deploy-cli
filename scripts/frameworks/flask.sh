#!/bin/bash

echo ""
echo "====================================="
echo " Flask Deployment"
echo "====================================="

# Check required files
if [ ! -f "clouddeploy.yml" ]; then
    echo "❌ clouddeploy.yml not found."
    exit 1
fi

if [ ! -f "Dockerfile" ]; then
    echo "❌ Dockerfile not found."
    exit 1
fi

echo "Reading configuration..."

# Read values from clouddeploy.yml
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"

source "$SCRIPT_DIR/utils.sh"

check_config

PROJECT_NAME=$(get_value name)
IMAGE_NAME=$(get_value image)
TAG=$(get_value tag)
USERNAME=$(get_value username)
REPOSITORY=$(get_value repository)

echo "Project      : $PROJECT_NAME"
echo "Image        : $IMAGE_NAME"
echo "Docker Hub   : $USERNAME/$REPOSITORY:$TAG"

echo ""
echo "Building Docker image..."

docker build -t $IMAGE_NAME .

if [ $? -ne 0 ]; then
    echo "❌ Docker build failed."
    exit 1
fi

echo "✅ Docker image built."

echo ""
echo "Tagging image..."

docker tag $IMAGE_NAME $USERNAME/$REPOSITORY:$TAG

echo "✅ Image tagged."

echo ""
echo "Pushing image to Docker Hub..."

docker push $USERNAME/$REPOSITORY:$TAG

if [ $? -ne 0 ]; then
    echo "❌ Docker push failed."
    exit 1
fi

echo "✅ Image pushed successfully."

