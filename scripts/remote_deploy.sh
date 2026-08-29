#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/utils.sh"

echo ""
echo "====================================="
echo " Remote Deployment"
echo "====================================="

check_config

PROJECT_DIR="$PWD"
STATE_FILE="$PROJECT_DIR/.clouddeploy-state"

# --------------------------------------
# Check infrastructure state
# --------------------------------------

if [ ! -f "$STATE_FILE" ]; then
    echo "❌ No CloudDeploy infrastructure found."
    echo ""
    echo "Run:"
    echo "clouddeploy provision"
    exit 1
fi

source "$STATE_FILE"

# --------------------------------------
# Read project configuration
# --------------------------------------

USERNAME=$(get_value username)
REPOSITORY=$(get_value repository)
TAG=$(get_value tag)

CONTAINER=$(get_value container_name)
HOST_PORT=$(get_value host_port)
CONTAINER_PORT=$(get_value container_port)

# --------------------------------------
# Validate infrastructure
# --------------------------------------

if [ -z "$PUBLIC_IP" ]; then
    echo "❌ EC2 public IP not found."
    echo "Run: clouddeploy provision"
    exit 1
fi

if [ -z "$KEY_FILE" ]; then
    echo "❌ SSH key information not found."
    exit 1
fi

if [ ! -f "$KEY_FILE" ]; then
    echo "❌ SSH key not found:"
    echo "$KEY_FILE"
    exit 1
fi

echo "EC2 Instance : $INSTANCE_ID"
echo "EC2 Public IP: $PUBLIC_IP"

echo ""
echo "Connecting to EC2..."

# --------------------------------------
# SSH key permissions
# --------------------------------------

chmod 400 "$KEY_FILE"

# --------------------------------------
# Remote deployment
# --------------------------------------

ssh \
    -o StrictHostKeyChecking=no \
    -o ConnectTimeout=10 \
    -i "$KEY_FILE" \
    ubuntu@"$PUBLIC_IP" <<EOF

echo "Checking Docker..."

if ! command -v docker >/dev/null 2>&1; then

    echo "Docker not found."
    echo "Installing Docker..."

    sudo apt-get update -y
    sudo apt-get install -y docker.io

    sudo systemctl enable docker
    sudo systemctl start docker

    echo "✅ Docker installed."

else

    echo "✅ Docker already installed."

fi

echo "Pulling latest image..."

sudo docker pull $USERNAME/$REPOSITORY:$TAG

echo "Stopping old container..."

sudo docker stop $CONTAINER || true

echo "Removing old container..."

sudo docker rm $CONTAINER || true

echo "Starting new container..."

sudo docker run -d \
    --name $CONTAINER \
    -p $HOST_PORT:$CONTAINER_PORT \
    $USERNAME/$REPOSITORY:$TAG
echo "Deployment Finished."

EOF

if [ $? -eq 0 ]; then

    echo ""
    echo "✅ Remote deployment successful."
    echo ""
    echo "Application:"
    echo "http://$PUBLIC_IP"

else

    echo ""
    echo "❌ Remote deployment failed."
    exit 1

fi