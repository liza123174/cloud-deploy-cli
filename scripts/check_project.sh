#!/bin/bash

echo "==================================="
echo "      Checking Project..."
echo "==================================="

# Check if inside a Git repository
if [ ! -d ".git" ]; then
    echo "❌ Error: Not a Git repository."
    echo "Run 'git init' first."
    exit 1
fi

# Detect project type
PROJECT_TYPE="unknown"

if [ -f "requirements.txt" ]; then
    PROJECT_TYPE="python"

    if grep -qi "flask" requirements.txt; then
        PROJECT_TYPE="flask"
    elif grep -qi "django" requirements.txt; then
        PROJECT_TYPE="django"
    fi

elif [ -f "package.json" ]; then

    if grep -qi "\"react\"" package.json; then
        PROJECT_TYPE="react"
    elif grep -qi "\"next\"" package.json; then
        PROJECT_TYPE="nextjs"
    else
        PROJECT_TYPE="node"
    fi

elif [ -f "pom.xml" ]; then
    PROJECT_TYPE="java"

elif [ -f "go.mod" ]; then
    PROJECT_TYPE="golang"

elif [ -f "Cargo.toml" ]; then
    PROJECT_TYPE="rust"

fi

echo "✅ Project Type: $PROJECT_TYPE"

# Save project type for other scripts
echo "$PROJECT_TYPE" > .clouddeploy_project

echo "Project check completed."