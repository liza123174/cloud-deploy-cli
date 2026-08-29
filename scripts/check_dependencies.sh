#!/bin/bash

echo "Checking dependencies..."

for cmd in git docker ssh; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "❌ $cmd is not installed."
        exit 1
    fi
done

echo "✅ All dependencies found."