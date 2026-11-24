#!/bin/bash
set -e

REGION="ap-southeast-2"
ACCOUNT_ID="480214343740"
REGISTRY="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DEPLOYMENT_DIR="$(dirname "$SCRIPT_DIR")"

IMAGE_URI=$(cat "$DEPLOYMENT_DIR/image_uri.txt")

echo "Authenticating with Amazon ECR..."

aws ecr get-login-password --region "$REGION" | \
docker login --username AWS --password-stdin "$REGISTRY"

echo "Pulling new Docker image: $IMAGE_URI"

docker pull "$IMAGE_URI"

echo "New image pulled successfully."
