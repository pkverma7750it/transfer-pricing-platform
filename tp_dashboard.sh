#!/bin/bash

# Colors for beautiful output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

clear
echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║     TRANSFER PRICING INTELLIGENCE PLATFORM - DASHBOARD     ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Get system stats
echo -e "${YELLOW}📊 SYSTEM STATUS${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Container stats
CONTAINERS=$(docker ps -q | wc -l)
echo -e "🐳 Running Containers: ${GREEN}$CONTAINERS${NC}"

# TP Engine
TP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8081/actuator/health 2>/dev/null)
if [ "$TP_STATUS" = "200" ]; then
    echo -e "🔧 TP Engine: ${GREEN}● Running${NC} (Port 8081)"
else
    echo -e "🔧 TP Engine: ${RED}● Down${NC}"
fi

# Risk Engine
RISK_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8082/health 2>/dev/null)
if [ "$RISK_STATUS" = "200" ]; then
    echo -e "⚠️  Risk Engine: ${GREEN}● Running${NC} (Port 8082)"
else
    echo -e "⚠️  Risk Engine: ${RED}● Down${NC}"
fi

# Database
if docker exec $(docker ps -qf "name=postgres") pg_isready -U tp_admin >/dev/null 2>&1; then
    echo -e "🗄️  Database: ${GREEN}● Connected${NC}"
else
    echo -e "🗄️  Database: ${RED}● Disconnected${NC}"
fi

# Redis
if docker exec $(docker ps -qf "name=redis") redis-cli ping >/dev/null 2>&1; then
    echo -e "⚡ Redis Cache: ${GREEN}● Active${NC}"
else
    echo -e "⚡ Redis Cache: ${RED}● Inactive${NC}"
fi

echo ""
echo -e "${YELLOW}🎯 QUICK ACTIONS${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "1) ${GREEN}Run Risk Analysis${NC}"
echo -e "2) ${GREEN}View Recent Analyses${NC}"
echo -e "3) ${GREEN}Check Industry Benchmarks${NC}"
echo -e "4) ${GREEN}View Service Logs${NC}"
echo -e "5) ${GREEN}Stop All Services${NC}"
echo -e "0) ${RED}Exit${NC}"
echo ""
echo -n "Select an option: "
read option

case $option in
    1)
        echo ""
        echo -e "${YELLOW}📝 Enter entity details:${NC}"
        echo -n "Entity ID: "
        read entity_id
        echo -n "Revenue (USD): "
        read revenue
        echo -n "Operating Profit (USD): "
        read profit
        echo -n "Industry (MANUFACTURING/TECHNOLOGY/RETAIL/SERVICES): "
        read industry
        echo -n "Country (US/IN/CN/DE/UK): "
        read country
        
        echo ""
        echo -e "${BLUE}Analyzing risk...${NC}"
        curl -s -X POST http://localhost:8082/api/v1/analyze-risk \
            -H "Content-Type: application/json" \
            -d "{
                \"entity_id\": \"$entity_id\",
                \"fiscal_year\": 2024,
                \"revenue\": $revenue,
                \"operating_profit\": $profit,
                \"operating_assets\": $(echo "$revenue * 0.5" | bc),
                \"industry_code\": \"$industry\",
                \"country_code\": \"$country\"
            }" | jq '.'
        ;;
    2)
        echo -e "${BLUE}Recent analyses would appear here${NC}"
        echo "Check PostgreSQL for historical data"
        ;;
    3)
        echo ""
        echo -e "${YELLOW}Industry Benchmarks:${NC}"
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        for industry in MANUFACTURING TECHNOLOGY RETAIL SERVICES; do
            echo -e "${GREEN}$industry:${NC}"
            curl -s http://localhost:8082/api/v1/benchmark/$industry | jq -r '"  Margin Range: \(.benchmark_margin_range[0])%-\(.benchmark_margin_range[1])% | ROA Range: \(.benchmark_roa_range[0])%-\(.benchmark_roa_range[1])%"'
        done
        ;;
    4)
        echo -e "${BLUE}Showing last 20 log lines...${NC}"
        docker-compose -f docker-compose.working.yml logs --tail=20
        ;;
    5)
        echo -e "${RED}Stopping all services...${NC}"
        docker-compose -f docker-compose.working.yml down
        echo -e "${GREEN}Services stopped${NC}"
        exit 0
        ;;
    0)
        exit 0
        ;;
esac
