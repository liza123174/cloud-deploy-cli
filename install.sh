#!/bin/bash

echo "======================================"
echo " Installing CloudDeploy CLI"
echo "======================================"

INSTALL_DIR="/opt/clouddeploy"

echo "Creating installation directory..."

sudo mkdir -p "$INSTALL_DIR"

echo "Copying project files..."

sudo cp -r ./* "$INSTALL_DIR"

sudo chmod +x "$INSTALL_DIR/clouddeploy.sh"
sudo chmod +x "$INSTALL_DIR/install.sh"
sudo chmod +x "$INSTALL_DIR/scripts/"*.sh
sudo chmod +x "$INSTALL_DIR/scripts/frameworks/"*.sh

echo "Creating command..."

sudo ln -sf "$INSTALL_DIR/clouddeploy.sh" /usr/local/bin/clouddeploy

echo ""
echo "======================================"
echo " Installation Successful!"
echo "======================================"

echo ""
echo "CloudDeploy installed at:"
echo "$INSTALL_DIR"

echo ""
echo "Run from anywhere using:"
echo ""

echo "clouddeploy init"
echo "clouddeploy deploy"
echo "clouddeploy status"