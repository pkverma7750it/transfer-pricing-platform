#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "========================================="
echo "Transfer Pricing Platform - Final Check"
echo "========================================="
echo ""

# Check containers
echo "📦 Container Status:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep -E "tp|risk|postgres|redis|kafka"

echo ""
echo "🔗 Service Endpoints:"

# TP Engine
TP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8081/api/v1/tp/info 2>/dev/null)
if [ "$TP_STATUS" = "200" ]; then
    echo -e "${GREEN}✅ TP Engine: http://localhost:8081 (Status: $TP_STATUS)${NC}"
else
    echo -e "${RED}❌ TP Engine: Not reachable (Status: $TP_STATUS)${NC}"
fi

# Risk Engine
RISK_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8082/health 2>/dev/null)
if [ "$RISK_STATUS" = "200" ]; then
    echo -e "${GREEN}✅ Risk Engine: http://localhost:8082 (Status: $RISK_STATUS)${NC}"
else
    echo -e "${RED}❌ Risk Engine: Not reachable (Status: $RISK_STATUS)${NC}"
fi

# PostgreSQL
if docker exec $(docker ps -qf "name=postgres") pg_isready -U tp_admin >/dev/null 2>&1; then
    echo -e "${GREEN}✅ PostgreSQL: localhost:5432${NC}"
else
    echo -e "${RED}❌ PostgreSQL: Not running${NC}"
fi

# Redis
if docker exec $(docker ps -qf "name=redis") redis-cli ping >/dev/null 2>&1; then
    echo -e "${GREEN}✅ Redis: localhost:6379${NC}"
else
    echo -e "${RED}❌ Redis: Not running${NC}"
fi

echo ""
echo "📝 Test Commands:"
echo "  # Test Risk Analysis"
echo "  curl -X POST http://localhost:8082/api/v1/analyze-risk -H \"Content-Type: application/json\" -d '{\"entity_id\":\"test\",\"fiscal_year\":2024,\"revenue\":10000000,\"operating_profit\":1000000,\"operating_assets\":5000000,\"industry_code\":\"MANUFACTURING\",\"country_code\":\"US\"}'"
echo ""
echo "  # Get Industry Benchmark"
echo "  curl http://localhost:8082/api/v1/benchmark/TECHNOLOGY"
echo ""
echo "  # Check TP Engine Info"
echo "  curl http://localhost:8081/api/v1/tp/info"

echo ""
echo "📊 Access URLs:"
echo "  - MinIO Console: http://localhost:9001 (tp_admin / Tp@2024Secure!)"
echo "  - Elasticsearch: http://localhost:9200"
echo "  - Kafka is running on port 9092"
