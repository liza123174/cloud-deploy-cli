#!/bin/bash

echo "====================================="
echo " CloudDeploy Deployment"
echo "====================================="

if [ ! -f ".clouddeploy_project" ]; then
    echo "❌ Project not initialized."
    echo "Run: clouddeploy init"
    exit 1
fi

PROJECT_TYPE=$(cat .clouddeploy_project)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --------------------------------------
# Build and push application
# --------------------------------------

case "$PROJECT_TYPE" in

    flask|python)
        bash "$SCRIPT_DIR/frameworks/flask.sh" || exit 1
        ;;

    django)
        bash "$SCRIPT_DIR/frameworks/django.sh" || exit 1
        ;;

    node)
        bash "$SCRIPT_DIR/frameworks/node.sh" || exit 1
        ;;

    react)
        bash "$SCRIPT_DIR/frameworks/react.sh" || exit 1
        ;;

    nextjs)
        bash "$SCRIPT_DIR/frameworks/nextjs.sh" || exit 1
        ;;

    *)
        echo "❌ Unsupported project type."
        exit 1
        ;;
esac

# --------------------------------------
# Provision AWS infrastructure
# --------------------------------------

echo ""
echo "====================================="
echo " AWS Infrastructure"
echo "====================================="
echo ""

bash "$SCRIPT_DIR/provision.sh"

if [ $? -ne 0 ]; then
    echo "❌ AWS provisioning failed."
    exit 1
fi

# --------------------------------------
# Deploy application remotely
# --------------------------------------

echo ""
echo "====================================="
echo " Remote Deployment"
echo "====================================="
echo ""

bash "$SCRIPT_DIR/remote_deploy.sh"

if [ $? -ne 0 ]; then
    echo "❌ Remote deployment failed."
    exit 1
fi

echo ""
echo "====================================="
echo " ✅ CloudDeploy Deployment Complete"
echo "====================================="