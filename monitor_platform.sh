#!/bin/bash

while true; do
    clear
    echo "========================================="
    echo "Transfer Pricing Platform - Live Monitor"
    echo "========================================="
    echo "Time: $(date)"
    echo ""
    
    # Container Status
    echo "📦 Containers:"
    docker ps --format "table {{.Names}}\t{{.Status}}" | grep -E "tp|risk|postgres|redis" | head -5
    
    # TP Engine Health
    TP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8081/actuator/health 2>/dev/null)
    echo -e "\n🔧 TP Engine: HTTP $TP_STATUS"
    
    # Risk Engine Health
    RISK_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8082/health 2>/dev/null)
    echo "⚠️  Risk Engine: HTTP $RISK_STATUS"
    
    # Database
    DB_CONN=$(docker exec $(docker ps -qf "name=postgres") psql -U tp_admin -d tp_platform -t -c "SELECT 1" 2>/dev/null | tr -d ' ')
    echo "🗄️  Database: $([ "$DB_CONN" = "1" ] && echo "Connected" || echo "Disconnected")"
    
    echo ""
    echo "Press Ctrl+C to exit"
    sleep 5
done
