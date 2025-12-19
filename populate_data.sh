#!/bin/bash
set -e

echo "Waiting for Elasticsearch to be ready..."
until curl -s http://localhost:9200 > /dev/null; do
    sleep 5
done
echo "Elasticsearch is ready."

echo "Fixing snapshot directory permissions..."
docker exec -u root demo-elasticsearch chown -R elasticsearch:elasticsearch /usr/share/elasticsearch/snapshots

echo "Cleaning up existing data if any..."
curl -s -X DELETE "http://localhost:9200/movies" > /dev/null || true
curl -s -X DELETE "http://localhost:9200/_snapshot/demo-repo/demo-snapshot" > /dev/null || true

echo "Creating sample index 'movies'..."
curl -X PUT "http://localhost:9200/movies" -H 'Content-Type: application/json' -d'
{
  "mappings": {
    "properties": {
      "title": { "type": "text" },
      "year": { "type": "integer" },
      "genre": { "type": "keyword" }
    }
  }
}
'

echo "Adding some documents..."
curl -X POST "http://localhost:9200/movies/_doc/1" -H 'Content-Type: application/json' -d'{"title": "The Matrix", "year": 1999, "genre": "Sci-Fi"}'
curl -X POST "http://localhost:9200/movies/_doc/2" -H 'Content-Type: application/json' -d'{"title": "Inception", "year": 2010, "genre": "Sci-Fi"}'
curl -X POST "http://localhost:9200/movies/_doc/3" -H 'Content-Type: application/json' -d'{"title": "The Godfather", "year": 1972, "genre": "Crime"}'

echo "Registering snapshot repository 'demo-repo'..."
curl -X PUT "http://localhost:9200/_snapshot/demo-repo" -H 'Content-Type: application/json' -d'
{
  "type": "fs",
  "settings": {
    "location": "/usr/share/elasticsearch/snapshots"
  }
}
'

echo "Taking snapshot 'demo-snapshot'..."
curl -X PUT "http://localhost:9200/_snapshot/demo-repo/demo-snapshot?wait_for_completion=true"

echo "Data population and snapshot complete."
