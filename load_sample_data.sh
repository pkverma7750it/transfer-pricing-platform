#!/bin/bash

echo "Loading sample Transfer Pricing data..."

# Sample Entity 1: US Distributor (Low Risk)
echo "Analyzing US Distributor..."
curl -s -X POST http://localhost:8082/api/v1/analyze-risk \
  -H "Content-Type: application/json" \
  -d '{
    "entity_id": "us-dist-001",
    "fiscal_year": 2024,
    "revenue": 50000000,
    "operating_profit": 6000000,
    "operating_assets": 25000000,
    "industry_code": "RETAIL",
    "country_code": "US",
    "employee_count": 500
  }' | jq '{entity_id, risk_level, risk_score, operating_margin, recommendations: .recommendations[0]}'

echo -e "\n"

# Sample Entity 2: India Manufacturer (Medium Risk)
echo "Analyzing India Manufacturer..."
curl -s -X POST http://localhost:8082/api/v1/analyze-risk \
  -H "Content-Type: application/json" \
  -d '{
    "entity_id": "ind-man-002",
    "fiscal_year": 2024,
    "revenue": 12000000,
    "operating_profit": 720000,
    "operating_assets": 6000000,
    "industry_code": "MANUFACTURING",
    "country_code": "IN",
    "employee_count": 200
  }' | jq '{entity_id, risk_level, risk_score, operating_margin, recommendations: .recommendations[0]}'

echo -e "\n"

# Sample Entity 3: China Tech (High Risk)
echo "Analyzing China Technology Company..."
curl -s -X POST http://localhost:8082/api/v1/analyze-risk \
  -H "Content-Type: application/json" \
  -d '{
    "entity_id": "chn-tech-003",
    "fiscal_year": 2024,
    "revenue": 8000000,
    "operating_profit": 240000,
    "operating_assets": 3000000,
    "industry_code": "TECHNOLOGY",
    "country_code": "CN",
    "employee_count": 120
  }' | jq '{entity_id, risk_level, risk_score, operating_margin, risk_factors: .risk_factors[0], recommendations: .recommendations[0]}'

echo -e "\n✅ Sample data loaded successfully!"
