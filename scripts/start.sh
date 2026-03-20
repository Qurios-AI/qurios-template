#!/usr/bin/env bash
# ==============================================================================
# Qurios Platform - Start All Services
# ==============================================================================
# Starts all three Qurios services in the background.
# Logs are written to logs/ directory.
#
# Usage:
#   ./scripts/start.sh        # Start all services
#   ./scripts/start.sh stop   # Stop all services
# ==============================================================================

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
LOG_DIR="$ROOT_DIR/logs"
PID_DIR="$ROOT_DIR/.pids"

mkdir -p "$LOG_DIR" "$PID_DIR"

# --------------------------------------------------------------------------
# Stop all services
# --------------------------------------------------------------------------
stop_services() {
    echo -e "${YELLOW}Stopping services...${NC}"
    for pidfile in "$PID_DIR"/*.pid; do
        if [ -f "$pidfile" ]; then
            pid=$(cat "$pidfile")
            service=$(basename "$pidfile" .pid)
            if kill -0 "$pid" 2>/dev/null; then
                kill "$pid" 2>/dev/null || true
                echo -e "  Stopped $service (PID $pid)"
            fi
            rm -f "$pidfile"
        fi
    done
    echo -e "${GREEN}All services stopped.${NC}"
}

if [ "${1:-}" = "stop" ]; then
    stop_services
    exit 0
fi

# --------------------------------------------------------------------------
# Check .env files exist
# --------------------------------------------------------------------------
check_env() {
    local missing=false
    for dir in qurios-all-tooluse qurios-memory-generation-pipeline qurios-collab-interface; do
        if [ ! -f "$ROOT_DIR/$dir/.env" ]; then
            echo -e "${RED}Missing $dir/.env - run ./scripts/setup.sh first${NC}"
            missing=true
        fi
    done
    if [ "$missing" = true ]; then
        exit 1
    fi
}

# --------------------------------------------------------------------------
# Start services
# --------------------------------------------------------------------------
start_services() {
    check_env

    echo -e "${GREEN}Starting Qurios services...${NC}"
    echo ""

    # Memory Pipeline (port 3001)
    echo "Starting Memory Pipeline (port 3001)..."
    cd "$ROOT_DIR/qurios-memory-generation-pipeline"
    npm run start:dev > "$LOG_DIR/memory-pipeline.log" 2>&1 &
    echo $! > "$PID_DIR/memory-pipeline.pid"
    cd "$ROOT_DIR"

    # Query Engine (port 8000)
    echo "Starting Query Engine (port 8000)..."
    cd "$ROOT_DIR/qurios-all-tooluse"
    source venv/bin/activate 2>/dev/null || true
    python main.py > "$LOG_DIR/query-engine.log" 2>&1 &
    echo $! > "$PID_DIR/query-engine.pid"
    cd "$ROOT_DIR"

    # Web App (port 8080)
    echo "Starting Web App (port 8080)..."
    cd "$ROOT_DIR/qurios-collab-interface"
    npm run dev > "$LOG_DIR/web-app.log" 2>&1 &
    echo $! > "$PID_DIR/web-app.pid"
    cd "$ROOT_DIR"

    echo ""
    echo -e "${GREEN}All services starting. Waiting for health checks...${NC}"
    sleep 5

    # Health checks
    echo ""
    echo "Service Status:"
    if curl -sf http://localhost:8000/ > /dev/null 2>&1; then
        echo -e "  Query Engine (8000):    ${GREEN}UP${NC}"
    else
        echo -e "  Query Engine (8000):    ${YELLOW}STARTING...${NC} (check logs/query-engine.log)"
    fi

    if curl -sf http://localhost:3001/health > /dev/null 2>&1; then
        echo -e "  Memory Pipeline (3001): ${GREEN}UP${NC}"
    else
        echo -e "  Memory Pipeline (3001): ${YELLOW}STARTING...${NC} (check logs/memory-pipeline.log)"
    fi

    echo -e "  Web App (8080):         ${GREEN}STARTING...${NC}"
    echo ""
    echo "Logs: $LOG_DIR/"
    echo "Stop:  ./scripts/start.sh stop"
    echo ""
    echo "Open http://localhost:8080 when all services are ready."
}

start_services
