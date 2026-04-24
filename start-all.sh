#!/bin/bash

echo "🚀 Starting Transfer Pricing Intelligence Platform"
echo "=================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check if a service is running
check_service() {
    if curl -s -f -o /dev/null $1; then
        echo -e "${GREEN}✅ $2 is running${NC}"
        return 0
    else
        echo -e "${RED}❌ $2 is not running${NC}"
        return 1
    fi
}

# Start infrastructure
echo -e "${YELLOW}📦 Starting infrastructure services...${NC}"
docker-compose -f docker-compose.full.yml up -d postgres redis elasticsearch minio zookeeper kafka

# Wait for services to be ready
echo -e "${YELLOW}⏳ Waiting for services to be ready...${NC}"
sleep 15

# Create Kafka topics
echo -e "${YELLOW}📨 Creating Kafka topics...${NC}"
./scripts/setup-kafka-topics.sh

# Build and start business services
echo -e "${YELLOW}🔨 Building business services...${NC}"
docker-compose -f docker-compose.full.yml build

echo -e "${YELLOW}🎯 Starting business services...${NC}"
docker-compose -f docker-compose.full.yml up -d tp-engine risk-engine frontend

# Start monitoring
echo -e "${YELLOW}📊 Starting monitoring services...${NC}"
docker-compose -f docker-compose.full.yml up -d prometheus grafana

# Wait for services to initialize
sleep 10

# Check all services
echo -e "\n${YELLOW}🔍 Checking service status...${NC}\n"
check_service "http://localhost:8081/actuator/health" "TP Calculation Engine"
check_service "http://localhost:8082/" "Risk Analysis Engine"
check_service "http://localhost:3000" "Frontend"
check_service "http://localhost:9090" "Prometheus"
check_service "http://localhost:3001" "Grafana"
check_service "http://localhost:9200" "Elasticsearch"
check_service "http://localhost:9001" "MinIO Console"

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}✅ Platform started successfully!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "\n📊 Access Points:"
echo -e "  🌐 Frontend:      ${GREEN}http://localhost:3000${NC}"
echo -e "  🔧 TP API:        ${GREEN}http://localhost:8081${NC}"
echo -e "  ⚠️  Risk API:      ${GREEN}http://localhost:8082${NC}"
echo -e "  📈 Grafana:       ${GREEN}http://localhost:3001${NC} (admin/admin)"
echo -e "  🔍 Prometheus:    ${GREEN}http://localhost:9090${NC}"
echo -e "  💾 MinIO Console: ${GREEN}http://localhost:9001${NC}"
echo -e "  🗄️  Redis Insight: ${GREEN}http://localhost:8002${NC}"
echo -e "\n📝 Test the API with: ./test_api.sh"
echo -e "🛑 Stop platform with: ./stop-all.sh\n"
