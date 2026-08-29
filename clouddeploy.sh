#!/bin/bash

SOURCE="${BASH_SOURCE[0]}"

while [ -L "$SOURCE" ]; do
    DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"
    SOURCE="$(readlink "$SOURCE")"

    [[ $SOURCE != /* ]] && SOURCE="$DIR/$SOURCE"
done

SCRIPT_DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"

case "$1" in

    init)

        echo "====================================="
        echo " CloudDeploy CLI Initialization"
        echo "====================================="

        bash "$SCRIPT_DIR/scripts/check_project.sh"

        if [ $? -ne 0 ]; then
            exit 1
        fi

        bash "$SCRIPT_DIR/scripts/generate_docker.sh"

        if [ $? -ne 0 ]; then
            exit 1
        fi

        bash "$SCRIPT_DIR/scripts/generate_config.sh"

        echo ""
        echo "======================================="
        echo " Project Initialized Successfully"
        echo "======================================="
        echo ""
        echo "Generated Files:"
        echo "✔ Dockerfile"
        echo "✔ .dockerignore"
        echo "✔ clouddeploy.yml"
        echo ""
        echo "Next Command:"
        echo "clouddeploy deploy"
       
        ;;

    deploy)

    bash "$SCRIPT_DIR/scripts/deploy.sh"
    ;;

    status)

    bash "$SCRIPT_DIR/scripts/status.sh"
    ;;

    *)

        echo "======================================"
        echo "        CloudDeploy CLI"
        echo "======================================"

        echo ""
        echo "Usage:"
        echo ""
        echo "clouddeploy init"
        echo "clouddeploy deploy"
        echo "clouddeploy status"
        echo ""

        echo "Supported Frameworks:"
        echo "✔ Flask"
        echo "✔ Python"
        echo "🚧 Django"
        echo "🚧 Node.js"
        echo "🚧 React"
        echo "🚧 Next.js"
        echo ""

        ;;

esac