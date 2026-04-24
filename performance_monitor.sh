#!/bin/bash

while true; do
    clear
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "           TRANSFER PRICING PLATFORM - PERFORMANCE"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Time: $(date '+%Y-%m-%d %H:%M:%S')"
    echo ""
    
    # Container Resource Usage
    echo "📊 Container Resources:"
    docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}" | head -5
    
    # API Latency
    TP_LATENCY=$(curl -s -o /dev/null -w "%{time_total}" http://localhost:8081/api/v1/tp/info 2>/dev/null)
    RISK_LATENCY=$(curl -s -o /dev/null -w "%{time_total}" http://localhost:8082/health 2>/dev/null)
    
    echo ""
    echo "⏱️  API Latency:"
    printf "  TP Engine:    %.3fs\n" $TP_LATENCY
    printf "  Risk Engine:  %.3fs\n" $RISK_LATENCY
    
    # Database Connections
    DB_CONNS=$(docker exec $(docker ps -qf "name=postgres") psql -U tp_admin -d tp_platform -t -c "SELECT count(*) FROM pg_stat_activity;" 2>/dev/null | tr -d ' ')
    echo ""
    echo "🗄️  Database Connections: $DB_CONNS"
    
    echo ""
    echo "Press Ctrl+C to exit"
    sleep 3
done
