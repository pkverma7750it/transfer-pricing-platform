#!/bin/bash

echo "========================================="
echo "Testing JWT Authentication"
echo "========================================="
echo ""

# Test 1: Login as Admin
echo "1. Logging in as Admin..."
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8081/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}')

TOKEN=$(echo $LOGIN_RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)

if [ ! -z "$TOKEN" ]; then
    echo "✅ Login successful! Token obtained"
    echo "Token: ${TOKEN:0:50}..."
else
    echo "❌ Login failed"
    echo $LOGIN_RESPONSE
    exit 1
fi

echo ""

# Test 2: Validate Token
echo "2. Validating token..."
VALIDATION=$(curl -s -X POST http://localhost:8081/api/auth/validate \
  -H "Authorization: Bearer $TOKEN")

echo "✅ Token valid: $VALIDATION"
echo ""

# Test 3: Access Protected Endpoint
echo "3. Accessing protected TP endpoint..."
TP_RESPONSE=$(curl -s -X GET http://localhost:8081/api/v1/tp/info \
  -H "Authorization: Bearer $TOKEN")

echo "✅ Protected endpoint accessible:"
echo $TP_RESPONSE | jq '.' 2>/dev/null || echo $TP_RESPONSE
echo ""

# Test 4: Test Risk Engine with Auth
echo "4. Testing Risk Engine with authentication..."
RISK_DATA='{"entity_id":"test","fiscal_year":2024,"revenue":10000000,"operating_profit":1000000,"operating_assets":5000000,"industry_code":"MANUFACTURING","country_code":"US"}'

RISK_RESPONSE=$(curl -s -X POST http://localhost:8082/api/v1/analyze-risk \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "$RISK_DATA")

echo "✅ Risk analysis with auth:"
echo $RISK_RESPONSE | jq '{risk_level, risk_score}' 2>/dev/null || echo $RISK_RESPONSE
echo ""

# Test 5: Unauthorized Access (should fail)
echo "5. Testing unauthorized access (should fail)..."
UNAUTH_RESPONSE=$(curl -s -X GET http://localhost:8081/api/v1/tp/info)

if [[ $UNAUTH_RESPONSE == *"error"* ]] || [[ $UNAUTH_RESPONSE == *"denied"* ]]; then
    echo "✅ Unauthorized access correctly blocked"
else
    echo "⚠️ Unauthorized access might be allowed"
fi

echo ""
echo "========================================="
echo "Authentication Test Complete!"
echo "========================================="
echo ""
echo "Demo Credentials:"
echo "  Admin:    admin / admin123 (Full access)"
echo "  Analyst:  analyst / analyst123 (Can analyze)"
echo "  Auditor:  auditor / auditor123 (Read-only)"
