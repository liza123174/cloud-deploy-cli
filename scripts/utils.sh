#!/bin/bash

CONFIG_FILE="clouddeploy.yml"

# Check configuration file exists
check_config() {
    if [ ! -f "$CONFIG_FILE" ]; then
        echo "❌ Error: $CONFIG_FILE not found."
        exit 1
    fi
}

# Read a value from clouddeploy.yml
get_value() {
    grep "$1:" "$CONFIG_FILE" | head -1 | awk '{print $2}'
}