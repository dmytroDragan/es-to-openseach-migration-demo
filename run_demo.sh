#!/bin/bash
set -e

# Get the directory where the script is located
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
PROJECT_ROOT="$(cd "$DIR/.." >/dev/null 2>&1 && pwd )"

# Detect Docker Host from current context
export DOCKER_HOST=$(docker context inspect --format '{{.Endpoints.docker.Host}}')
echo "Using DOCKER_HOST: $DOCKER_HOST"


echo "Starting Docker Compose services..."
cd "$DIR"
docker-compose up -d

echo "Populating data in Elasticsearch..."
./populate_data.sh

echo "Waiting for OpenSearch to be ready..."
until curl -s http://localhost:29200 > /dev/null; do
    sleep 5
done
echo "OpenSearch is ready."

echo "Running metadata evaluation..."
docker-compose exec -T migration-console bash -ic "console metadata evaluate"

echo "Demo complete!"
echo "You can now explore the clusters:"
echo "Elasticsearch: http://localhost:9200"
echo "OpenSearch: http://localhost:29200 (Security disabled)"
