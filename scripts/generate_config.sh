#!/bin/bash

echo ""
echo "Generating clouddeploy.yml..."

# --------------------------------------
# Project information
# --------------------------------------

PROJECT_NAME=$(basename "$PWD" \
    | tr '[:upper:]' '[:lower:]' \
    | tr ' ' '-')

PROJECT_TYPE=$(cat .clouddeploy_project)

echo ""
echo "Please enter the deployment configuration."

# --------------------------------------
# Docker Hub
# --------------------------------------

read -p "Docker Hub Username: " DOCKER_USERNAME

if [ -z "$DOCKER_USERNAME" ]; then
    echo "❌ Docker Hub username is required."
    exit 1
fi

# --------------------------------------
# Cleanup preference
# --------------------------------------

read -p "Remove old Docker images after update? (y/n) [n]: " CLEANUP_INPUT

if [[ "$CLEANUP_INPUT" =~ ^[Yy]$ ]]; then
    CLEANUP_IMAGES=true
else
    CLEANUP_IMAGES=false
fi

# --------------------------------------
# Generate configuration
# --------------------------------------

cat > clouddeploy.yml <<EOF

project:
  name: $PROJECT_NAME
  framework: $PROJECT_TYPE

docker:
  image: $PROJECT_NAME
  tag: latest
  port: 5000

dockerhub:
  username: $DOCKER_USERNAME
  repository: $PROJECT_NAME

deployment:
  provider: aws
  platform: ec2
  container_name: $PROJECT_NAME
  host_port: 80
  container_port: 5000
  cleanup_old_images: $CLEANUP_IMAGES
  
server:
  name: production
  host: auto
  user: ubuntu
  ssh_key: auto

EOF

echo ""
echo "====================================="
echo " Configuration Generated"
echo "====================================="
echo ""

echo "Project      : $PROJECT_NAME"
echo "Framework    : $PROJECT_TYPE"
echo "Docker Hub   : $DOCKER_USERNAME/$PROJECT_NAME"
echo "Server       : Automatic AWS EC2"

echo ""
echo "✅ clouddeploy.yml generated successfully."
echo ""
echo "Next command:"
echo "clouddeploy provision"
