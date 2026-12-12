#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "Starting MDX Big Data Lab..."

docker compose up -d bigdata hue

echo "Waiting for Hadoop..."

READY=0
for i in $(seq 1 90); do
    if docker compose exec -T bigdata hdfs dfs -ls / >/dev/null 2>&1; then
        READY=1
        break
    fi
    sleep 5
done

if [ "$READY" -ne 1 ]; then
    echo "Hadoop failed to become ready."
    exit 1
fi

echo "Configuring Hadoop permissions..."

docker compose cp mdx-config/core-site.xml bigdata:/opt/hadoop/etc/hadoop/core-site.xml

docker compose exec -T bigdata hdfs dfsadmin -refreshSuperUserGroupsConfiguration

echo "Creating HDFS home directory..."

docker compose exec -T bigdata hdfs dfs -mkdir -p /user/admin
docker compose exec -T bigdata hdfs dfs -chown admin /user/admin

echo "MDX Big Data Lab is ready!"

docker compose ps
