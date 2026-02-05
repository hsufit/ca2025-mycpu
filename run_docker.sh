#!/bin/bash

# Docker image name
IMAGE_NAME="chisel-cpu-dev"

# Build Docker image if it doesn't exist
if [[ "$(docker images -q $IMAGE_NAME 2> /dev/null)" == "" ]]; then
    echo "Building Docker image: $IMAGE_NAME"
    docker build -t $IMAGE_NAME .
else
    echo "Docker image $IMAGE_NAME already exists"
    read -p "Do you want to rebuild it? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Rebuilding Docker image: $IMAGE_NAME"
        docker build -t $IMAGE_NAME .
    fi
fi

# Run Docker container with current directory mounted
echo "Starting Docker container..."
docker run -it --rm \
    -v "$(pwd)":/workspace \
    -v "$(pwd)/riscv":/opt/riscv \
    -w /workspace \
    $IMAGE_NAME \
    /bin/bash

echo "Docker container exited"
