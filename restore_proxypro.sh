#!/bin/bash

echo "🚀 ProxyPro Insight Bootstrap Starting..."

# Set working directory
PROJECT_DIR="$HOME/proxypro-insight"
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

# Clone latest code if missing
if [ ! -d ".git" ]; then
  git clone https://github.com/proxyproinsight/proxypro-insight.git "$PROJECT_DIR"
  cd "$PROJECT_DIR"
fi

# Create .env from example
if [ ! -f ".env" ] && [ -f ".env.example" ]; then
  cp .env.example .env
  echo "✅ .env created from .env.example"
fi

# Create sources.txt if missing
if [ ! -f "sources.txt" ]; then
  curl -sSL https://raw.githubusercontent.com/proxyproinsight/proxypro-insight-bootstrap/main/sources.txt -o sources.txt
  echo "✅ sources.txt downloaded"
fi

# Add Docker healthcheck
if ! grep -q "healthcheck:" docker-compose.yml; then
  echo "🛠️ Adding Docker healthcheck..."
  echo "
  healthcheck:
    test: [\"CMD-SHELL\", \"python -c 'import os, sys; p=\\\"data/working.txt\\\"; sys.exit(0) if (os.path.exists(p) and os.path.getsize(p)>0) else sys.exit(1)'\"]
    interval: 60s
    timeout: 10s
    retries: 3
  " >> docker-compose.yml
fi

# Build and launch
docker compose build --no-cache
docker compose up --remove-orphans
