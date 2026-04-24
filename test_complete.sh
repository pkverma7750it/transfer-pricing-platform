#!/bin/bash

echo "🧪 Testing Transfer Pricing Platform API"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# Test TP Engine
echo -e "\n📊 Testing TP Calculation Engine..."
TP_RESPONSE=$(curl -s -X POST http://localhost:8081/api/v1/tp/analyze/123e4567-e89b-12d3-a456-426614174000/2024)
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ TP Engine is responding${NC}"
    echo "$TP_RESPONSE" | jq '.' 2>/dev/null || echo "$TP_RESPONSE"
else
    echo -e "${RED}❌ TP Engine not responding${NC}"
fi

# Test Risk Engine
echo -e "\n⚠️  Testing Risk Analysis Engine..."
RISK_DATA='{
    "entity_id": "123e4567-e89b-12d3-a456-426614174000",
    "fiscal_year": 2024,
    "revenue": 10000000,
    "operating_profit": 500000,
    "operating_assets": 5000000,
    "industry_code": "MANUFACTURING",
    "country_code": "US"
}'

RISK_RESPONSE=$(curl -s -X POST http://localhost:8082/api/v1/analyze-risk \
    -H "Content-Type: application/json" \
    -d "$RISK_DATA")

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Risk Engine is responding${NC}"
    echo "$RISK_RESPONSE" | jq '.' 2>/dev/null || echo "$RISK_RESPONSE"
else
    echo -e "${RED}❌ Risk Engine not responding${NC}"
fi

# Test Frontend
echo -e "\n🌐 Testing Frontend..."
if curl -s -f -o /dev/null http://localhost:3000; then
    echo -e "${GREEN}✅ Frontend is accessible${NC}"
else
    echo -e "${RED}❌ Frontend not accessible${NC}"
fi

echo -e "\n✅ Testing complete!\n"
