#!/usr/bin/env bash
# ==============================================================================
# Qurios Platform - Setup Script
# ==============================================================================
# This script clones all repositories, installs dependencies, and prepares
# the environment for local development.
#
# Usage:
#   chmod +x scripts/setup.sh
#   ./scripts/setup.sh
#
# Prerequisites:
#   - Node.js 20+
#   - Python 3.12+
#   - Git
# ==============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log()   { echo -e "${GREEN}[SETUP]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }
info()  { echo -e "${BLUE}[INFO]${NC} $1"; }

# --------------------------------------------------------------------------
# Check prerequisites
# --------------------------------------------------------------------------
check_prerequisites() {
    log "Checking prerequisites..."

    if ! command -v git &> /dev/null; then
        error "git is not installed. Please install git first."
        exit 1
    fi

    if ! command -v node &> /dev/null; then
        error "Node.js is not installed. Please install Node.js 20+ first."
        exit 1
    fi

    NODE_VERSION=$(node -v | sed 's/v//' | cut -d. -f1)
    if [ "$NODE_VERSION" -lt 18 ]; then
        error "Node.js 18+ required. Found: $(node -v)"
        exit 1
    fi

    if ! command -v python3 &> /dev/null; then
        error "Python 3 is not installed. Please install Python 3.12+ first."
        exit 1
    fi

    if ! command -v pip3 &> /dev/null && ! command -v pip &> /dev/null; then
        error "pip is not installed. Please install pip first."
        exit 1
    fi

    log "Prerequisites OK (Node $(node -v), Python $(python3 --version 2>&1 | awk '{print $2}'))"
}

# --------------------------------------------------------------------------
# Clone repositories
# --------------------------------------------------------------------------
clone_repos() {
    log "Cloning repositories..."

    REPOS=(
        "qurios-all-tooluse"
        "qurios-memory-generation-pipeline"
        "qurios-collab-interface"
        "qurios-documentation"
    )

    for repo in "${REPOS[@]}"; do
        if [ -d "$repo" ]; then
            info "$repo already exists, skipping clone"
        else
            log "Cloning $repo..."
            git clone "https://github.com/Qurios-AI/${repo}.git"
        fi
    done

    log "All repositories cloned."
}

# --------------------------------------------------------------------------
# Install dependencies
# --------------------------------------------------------------------------
install_dependencies() {
    log "Installing dependencies..."

    # Query Engine (Python)
    log "Setting up Query Engine (Python)..."
    cd qurios-all-tooluse
    if [ ! -d "venv" ]; then
        python3 -m venv venv
    fi
    source venv/bin/activate
    pip install --upgrade pip --quiet
    pip install -r requirements.txt --quiet
    deactivate
    cd ..
    log "Query Engine dependencies installed."

    # Memory Pipeline (Node.js)
    log "Setting up Memory Pipeline (Node.js)..."
    cd qurios-memory-generation-pipeline
    npm install --silent
    cd ..
    log "Memory Pipeline dependencies installed."

    # Web App (Node.js)
    log "Setting up Web App (Node.js)..."
    cd qurios-collab-interface
    npm install --silent
    cd ..
    log "Web App dependencies installed."
}

# --------------------------------------------------------------------------
# Set up environment files
# --------------------------------------------------------------------------
setup_env_files() {
    log "Setting up environment files..."

    # Copy .env.example to each service if .env doesn't exist
    if [ -f ".env" ]; then
        info "Root .env already exists"
    elif [ -f ".env.example" ]; then
        cp .env.example .env
        warn "Created .env from .env.example - YOU MUST edit it with your credentials"
    fi

    # Query Engine
    if [ ! -f "qurios-all-tooluse/.env" ]; then
        if [ -f "qurios-all-tooluse/.env.example" ]; then
            cp qurios-all-tooluse/.env.example qurios-all-tooluse/.env
            warn "Created qurios-all-tooluse/.env - edit with your credentials"
        fi
    else
        info "qurios-all-tooluse/.env already exists"
    fi

    # Memory Pipeline
    if [ ! -f "qurios-memory-generation-pipeline/.env" ]; then
        if [ -f "qurios-memory-generation-pipeline/.env.example" ]; then
            cp qurios-memory-generation-pipeline/.env.example qurios-memory-generation-pipeline/.env
            warn "Created qurios-memory-generation-pipeline/.env - edit with your credentials"
        fi
    else
        info "qurios-memory-generation-pipeline/.env already exists"
    fi

    # Web App
    if [ ! -f "qurios-collab-interface/.env" ]; then
        if [ -f "qurios-collab-interface/.env.example" ]; then
            cp qurios-collab-interface/.env.example qurios-collab-interface/.env
            warn "Created qurios-collab-interface/.env - edit with your credentials"
        fi
    else
        info "qurios-collab-interface/.env already exists"
    fi
}

# --------------------------------------------------------------------------
# Print next steps
# --------------------------------------------------------------------------
print_next_steps() {
    echo ""
    echo "=================================================================="
    echo -e "${GREEN}  Qurios setup complete!${NC}"
    echo "=================================================================="
    echo ""
    echo "Next steps:"
    echo ""
    echo "  1. Edit your .env files with real credentials:"
    echo "     - Supabase URL + Key  (https://supabase.com)"
    echo "     - Mem0 API Key        (https://mem0.ai)"
    echo "     - Gemini API Key      (https://aistudio.google.com)"
    echo ""
    echo "  2. Run database migrations:"
    echo "     - Open Supabase SQL Editor"
    echo "     - Run: qurios-memory-generation-pipeline/migrations/minds-schema.sql"
    echo "     - Run: qurios-all-tooluse/migrations/add_user_id_to_api_partners.sql"
    echo ""
    echo "  3. Start the services (in separate terminals):"
    echo ""
    echo "     # Terminal 1: Memory Pipeline"
    echo "     cd qurios-memory-generation-pipeline && npm run start:dev"
    echo ""
    echo "     # Terminal 2: Query Engine"
    echo "     cd qurios-all-tooluse && source venv/bin/activate && python main.py"
    echo ""
    echo "     # Terminal 3: Web App"
    echo "     cd qurios-collab-interface && npm run dev"
    echo ""
    echo "  4. Open http://localhost:8080 in your browser"
    echo ""
    echo "  5. Try the examples in the examples/ directory"
    echo ""
    echo "For detailed instructions, see README.md"
    echo "=================================================================="
}

# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------
main() {
    echo ""
    echo "=================================================================="
    echo "  Qurios Platform - Local Development Setup"
    echo "  An open-source template for building AI digital minds"
    echo "=================================================================="
    echo ""

    check_prerequisites
    clone_repos
    install_dependencies
    setup_env_files
    print_next_steps
}

main "$@"
