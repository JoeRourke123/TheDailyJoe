#!/bin/bash
set -e

# Deployment script for Mac Mini
PROJECT_NAME="daily-joe"
DEPLOY_PATH="/opt/${PROJECT_NAME}"
COMPOSE_FILE="docker-compose.prod.yml"

echo "🚀 Starting deployment of ${PROJECT_NAME}..."

# Create deployment directory if it doesn't exist
sudo mkdir -p ${DEPLOY_PATH}
sudo chown $USER:staff ${DEPLOY_PATH}

# Copy project files
echo "📁 Copying project files..."
rsync -av --exclude='.git' --exclude='node_modules' --exclude='__pycache__' \
    --exclude='.pytest_cache' --exclude='.vscode' . ${DEPLOY_PATH}/

cd ${DEPLOY_PATH}

# Pull latest images
echo "📥 Pulling latest Docker images..."
docker-compose -f ${COMPOSE_FILE} pull

# Stop existing containers
echo "⏹️  Stopping existing containers..."
docker-compose -f ${COMPOSE_FILE} down

# Start new containers
echo "▶️  Starting new containers..."
docker-compose -f ${COMPOSE_FILE} up -d

# Clean up old images
echo "🧹 Cleaning up old Docker images..."
docker system prune -f

echo "✅ Deployment completed successfully!"
echo "🌐 Application should be available on port 8000"

# Health check
echo "🔍 Running health check..."
sleep 10
if curl -f http://localhost:8000/health > /dev/null 2>&1; then
    echo "✅ Health check passed!"
else
    echo "❌ Health check failed!"
    docker-compose -f ${COMPOSE_FILE} logs --tail=50
    exit 1
fi