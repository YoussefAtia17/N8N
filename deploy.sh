#!/bin/bash

# Configuration
SERVER_IP="154.12.226.221"
USER="root"
REMOTE_DIR="/root/ai-api"

echo "📦 Compressing files..."
COPYFILE_DISABLE=1 tar -czf ai-api.tar.gz --exclude=ai-api.tar.gz .

echo "📤 Uploading to server (Please enter password if asked)..."
scp -o StrictHostKeyChecking=no ai-api.tar.gz $USER@$SERVER_IP:/root/

echo "🚀 Deploying on server..."
ssh -o StrictHostKeyChecking=no $USER@$SERVER_IP "mkdir -p $REMOTE_DIR && \
tar -xzf /root/ai-api.tar.gz -C $REMOTE_DIR && \
cd $REMOTE_DIR && \
docker-compose down --remove-orphans && \
docker-compose up --build -d"

echo "✅ DONE! Server should be running on port 8001"
