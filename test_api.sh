#!/bin/bash

echo "🧪 Testing API endpoints..."

# Test Risk Engine
echo "Testing Risk Analysis Engine..."
curl -X POST http://localhost:8082/api/v1/analyze-risk \
  -H "Content-Type: application/json" \
  -d '{
    "entity_id": "123e4567-e89b-12d3-a456-426614174000",
    "fiscal_year": 2024,
    "revenue": 10000000,
    "operating_profit": 500000,
    "operating_assets": 5000000,
    "industry_code": "MANUFACTURING",
    "country_code": "US"
  }' | jq .

echo "✅ Testing complete"
