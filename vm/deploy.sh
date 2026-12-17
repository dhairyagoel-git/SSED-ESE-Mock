#!/usr/bin/env bash
set -euo pipefail

REGISTRY="${1:-192.168.56.1:5000}"

docker network inspect app-net >/dev/null 2>&1 || docker network create --driver bridge app-net

docker pull "${REGISTRY}/ssed-backend:1.0.0"
docker pull "${REGISTRY}/ssed-frontend:1.0.0"
docker pull postgres:16-alpine
docker pull redis:7-alpine

docker rm -f taskflow-frontend taskflow-backend taskflow-postgres taskflow-redis >/dev/null 2>&1 || true

docker run -d \
  --name taskflow-postgres \
  --network app-net \
  --network-alias postgres \
  --restart unless-stopped \
  -e POSTGRES_DB=taskflow \
  -e POSTGRES_USER=taskflow_user \
  -e POSTGRES_PASSWORD=change_this_db_password \
  -v /opt/taskflow-db/init.sql:/docker-entrypoint-initdb.d/init.sql:ro \
  postgres:16-alpine

docker run -d \
  --name taskflow-redis \
  --network app-net \
  --network-alias redis \
  --restart unless-stopped \
  redis:7-alpine

docker run -d \
  --name taskflow-backend \
  --network app-net \
  --network-alias backend \
  --restart unless-stopped \
  -e PORT=3000 \
  -e DATABASE_URL=postgresql://taskflow_user:change_this_db_password@postgres:5432/taskflow \
  -e REDIS_URL=redis://redis:6379 \
  -e JWT_SECRET=taskflow_vm_local_jwt_secret \
  "${REGISTRY}/ssed-backend:1.0.0"

docker run -d \
  --name taskflow-frontend \
  --network app-net \
  --network-alias frontend \
  --restart unless-stopped \
  -p 80:80 \
  "${REGISTRY}/ssed-frontend:1.0.0"

docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
