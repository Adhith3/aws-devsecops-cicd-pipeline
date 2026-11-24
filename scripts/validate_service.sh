#!/bin/bash
set -e

CONTAINER_NAME="aws-devsecops-website"

echo "Validating application deployment..."

if ! docker ps --filter "name=^/${CONTAINER_NAME}$" --filter "status=running" | grep -q "$CONTAINER_NAME"; then
    echo "ERROR: Application container is not running."
    exit 1
fi

echo "Container is running."

for attempt in {1..10}; do
    if curl --fail --silent http://localhost/ > /dev/null; then
        echo "Application health check successful."
        exit 0
    fi

    echo "Waiting for application to become available... ($attempt/10)"
    sleep 5
done

echo "ERROR: Application did not respond successfully."
exit 1
