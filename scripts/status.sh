#!/bin/bash

echo "====================================="
echo "      CloudDeploy Status"
echo "====================================="

echo ""

# Git
if command -v git >/dev/null 2>&1; then
    echo "Git              : Installed"
else
    echo "Git              : Not Installed"
fi

# Docker
if command -v docker >/dev/null 2>&1; then
    echo "Docker           : Installed"
else
    echo "Docker           : Not Installed"
fi

# Dockerfile
if [ -f Dockerfile ]; then
    echo "Dockerfile       : Found"
else
    echo "Dockerfile       : Missing"
fi

# Config
if [ -f clouddeploy.yml ]; then
    echo "Configuration    : Found"
else
    echo "Configuration    : Missing"
fi

# Project
if [ -f .clouddeploy_project ]; then
    echo "Project Info     : Found"
else
    echo "Project Info     : Missing"
fi

echo ""
echo "Status Check Complete."