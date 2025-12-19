# OpenSearch Migrations Demo

This demo showcases the metadata migration evaluation between Elasticsearch and OpenSearch.

## Prerequisites

- Docker and Docker Compose
- Rancher Desktop or Docker Desktop running

## What's included

- **Elasticsearch 8.12.2**: Source cluster.
- **OpenSearch 2.15.0**: Target cluster.
- **Migration Console**: Tooling to run metadata evaluation, public.ecr.aws/opensearchproject/opensearch-migrations-console:latest
- **Mock Data**: A script to populate Elasticsearch with a sample index and take a snapshot.

## How to run

1.  Ensure Docker is running.
2.  Run the master script:
    ```bash
    ./demo/run_demo.sh
    ```

The script will:
- Start the clusters using Docker Compose.
- Populate Elasticsearch with mock data (`movies` index).
- Register a snapshot repository and take a snapshot.
- Run `console metadata evaluate` to show the migration plan.

## Exploring the clusters

- **Elasticsearch**: [http://localhost:9200](http://localhost:9200)
- **OpenSearch**: [http://localhost:29200](http://localhost:29200) (Security disabled)

## Cleanup

To stop and remove the containers and volumes:
```bash
cd demo
docker-compose down -v
```
