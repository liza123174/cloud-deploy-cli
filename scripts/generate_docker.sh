#!/bin/bash

echo ""
echo "Generating Dockerfile..."

PROJECT_TYPE=$(cat .clouddeploy_project)

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"/../templates && pwd)"

case "$PROJECT_TYPE" in

    flask|python)

        cp "$TEMPLATE_DIR/Dockerfile.template" Dockerfile
        cp "$TEMPLATE_DIR/dockerignore.template" .dockerignore

        echo "✅ Dockerfile generated."
        echo "✅ .dockerignore generated."
        ;;

    node|react|nextjs)

        cp "$TEMPLATE_DIR/Dockerfile.template" Dockerfile
        cp "$TEMPLATE_DIR/dockerignore.template" .dockerignore

        echo "✅ Dockerfile generated."
        echo "✅ .dockerignore generated."
        ;;

    *)

        echo "❌ Unsupported project type."
        exit 1
        ;;

esac