#!/bin/bash

# Wait for Kafka to be ready
echo "Waiting for Kafka to be ready..."
sleep 10

# Create Kafka topics
docker exec -it $(docker ps | grep kafka | awk '{print $1}') kafka-topics \
  --create --if-not-exists \
  --bootstrap-server localhost:9092 \
  --topic tp.financials.ingested \
  --partitions 3 \
  --replication-factor 1

docker exec -it $(docker ps | grep kafka | awk '{print $1}') kafka-topics \
  --create --if-not-exists \
  --bootstrap-server localhost:9092 \
  --topic tp.analysis.requested \
  --partitions 3 \
  --replication-factor 1

docker exec -it $(docker ps | grep kafka | awk '{print $1}') kafka-topics \
  --create --if-not-exists \
  --bootstrap-server localhost:9092 \
  --topic tp.analysis.completed \
  --partitions 3 \
  --replication-factor 1

docker exec -it $(docker ps | grep kafka | awk '{print $1}') kafka-topics \
  --create --if-not-exists \
  --bootstrap-server localhost:9092 \
  --topic tp.risk.analyzed \
  --partitions 3 \
  --replication-factor 1

docker exec -it $(docker ps | grep kafka | awk '{print $1}') kafka-topics \
  --create --if-not-exists \
  --bootstrap-server localhost:9092 \
  --topic tp.document.generated \
  --partitions 2 \
  --replication-factor 1

echo "✅ Kafka topics created successfully!"

# List all topics
echo "📋 Available topics:"
docker exec -it $(docker ps | grep kafka | awk '{print $1}') kafka-topics \
  --list \
  --bootstrap-server localhost:9092
