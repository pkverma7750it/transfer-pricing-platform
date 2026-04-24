#!/bin/bash

echo "🚀 Starting Transfer Pricing Automation Platform..."

# Start infrastructure services
echo "📦 Starting PostgreSQL, Redis, Elasticsearch, Kafka..."
docker-compose up -d postgres redis elasticsearch zookeeper kafka

# Wait for services to be ready
echo "⏳ Waiting for services to be ready..."
sleep 10

# Build and start Spring Boot service
echo "☕ Building TP Calculation Engine..."
cd services/tp-calculation-engine
mvn clean package -DskipTests
cd ../..

# Start all services
echo "🎯 Starting all services..."
docker-compose up -d

echo "✅ Platform started successfully!"
echo "📊 Access services at:"
echo "  - TP Engine API: http://localhost:8081"
echo "  - Risk Engine API: http://localhost:8082"
echo "  - PostgreSQL: localhost:5432"
echo "  - Redis Insight: http://localhost:8002"
echo "  - Elasticsearch: http://localhost:9200"
