#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DEPLOYMENT_DIR="$(dirname "$SCRIPT_DIR")"

IMAGE_URI=$(cat "$DEPLOYMENT_DIR/image_uri.txt")

echo "Starting deployment..."

echo "Stopping existing container..."
docker rm -f aws-devsecops-website || true

echo "Starting new container..."
docker run -d \
  --name aws-devsecops-website \
  --restart unless-stopped \
  -p 80:8080 \
  "$IMAGE_URI"

echo "Application started successfully."
