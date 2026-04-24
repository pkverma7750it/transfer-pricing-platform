#!/bin/bash

echo "🛑 Stopping Transfer Pricing Intelligence Platform..."
docker-compose -f docker-compose.full.yml down
echo "✅ Platform stopped"
