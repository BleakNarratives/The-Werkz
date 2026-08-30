#!/bin/bash

# =============================================================================
# 🚀 FORCE MULTIPLIER - THE WERKZ MASTER DEPLOYMENT SCRIPT
# =============================================================================
# 
# This script is your FORCE MULTIPLIER.
# One command to rule them all. One script to deploy them all.
# 
# Usage:
#   ./force_multiplier.sh                  # Interactive mode
#   ./force_multiplier.sh deploy outclaw   # Deploy OutcLaw
#   ./force_multiplier.sh deploy all        # Deploy EVERYTHING
#   ./force_multiplier.sh status            # Check all deployments
#   ./force_multiplier.sh cleanup           # Clean up all deployments
# 
# =============================================================================

set -e  # Exit on error

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# =============================================================================
# CONFIGURATION
# =============================================================================

WORKZ_DIR="/home/bleaknarratives/The-Werkz"
OUTCLAW_DIR="$WORKZ_DIR/OutcLaw"
PLE_DIR="$WORKZ_DIR/Product-Launch-Engine"

# GitHub URLs
GH_OUTCLAW="https://github.com/BleakNarratives/OutcLaw"
GH_PLE="https://github.com/BleakNarratives/Product-Launch-Engine"
GH_VIBE_SYNC="https://github.com/BleakNarratives/vibe-sync-skill"
GH_WERKZ="https://github.com/BleakNarratives/The-Werkz"

# =============================================================================
# ASCII ART
# =============================================================================

show_header() {
    echo -e "${PURPLE}
╔══════════════════════════════════════════════════════════════════════╗
║                                                                      ║
║     ██████╗ ██╗   ██╗██████╗ ███████╗██████╗ ██╗     ███████╗        ║
║     ██╔══██╗██║   ██║██╔══██╗██╔════╝██╔══██╗██║     ██╔════╝        ║
║     ██████╔╝██║   ██║██████╔╝█████╗  ██║  ██║██║     █████╗          ║
║     ██╔═══╝ ██║   ██║██╔══██╗██╔══╝  ██║  ██║██║     ██╔══╝          ║
║     ██║     ╚██████╔╝██║  ██║███████╗███████╔╝███████╗███████╗        ║
║     ╚═╝      ╚═════╝ ╚═╝  ╚═╝╚══════╝╚══════╝ ╚══════╝╚══════╝        ║
║                                                                      ║
║              ███████╗██████╗ ██████╗ ██╗██████╗                  ║
║              ██╔════╝██╔══██╗██╔══██╗██║██╔══██╗                 ║
║              █████╗  ██║   ██║██║  ██║██║██████╔╝                 ║
║              ██╔══╝  ██║   ██║██║  ██║██║██╔══██╗                 ║
║              ██║     ╚██████╔╝██████╔╝██║██║  ██║                 ║
║              ╚═╝      ╚═════╝ ╚══════╝╚═╝╚═╝  ╚═╝                 ║
║                                                                      ║
║              🚀 THE WERKZ FORCE MULTIPLIER 🚀                       ║
║              Deploy All The Things With One Command                  ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
${NC}"
}

show_section() {
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════${NC}"
}

success() {
    echo -e "${GREEN}✓${NC} $1"
}

warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

error() {
    echo -e "${RED}✗${NC} $1"
}

info() {
    echo -e "${CYAN}ℹ${NC} $1"
}

bold() {
    echo -e "${BOLD}$1${NC}"
}

# =============================================================================
# HELP
# =============================================================================

show_help() {
    show_header
    echo ""
    bold "USAGE:"
    echo ""
    echo "  ./force_multiplier.sh                  # Interactive mode"
    echo "  ./force_multiplier.sh deploy <project> # Deploy specific project"
    echo "  ./force_multiplier.sh deploy all        # Deploy ALL projects"
    echo "  ./force_multiplier.sh status           # Check deployment status"
    echo "  ./force_multiplier.sh cleanup          # Clean up deployments"
    echo "  ./force_multiplier.sh test             # Test all deployments"
    echo "  ./force_multiplier.sh update           # Update all repos"
    echo ""
    bold "PROJECTS:"
    echo ""
    echo "  outclaw       - OutcLaw legal research API"
    echo "  outclaw-web   - OutcLaw Streamlit web interface"
    echo "  vertical-ai   - Vertical AI Boardroom"
    echo "  equinex       - EquiNex Universal Dashboard"
    echo "  payment       - Payment System"
    echo "  all           - All projects"
    echo ""
    bold "EXAMPLES:"
    echo ""
    echo "  ./force_multiplier.sh deploy outclaw"
    echo "  ./force_multiplier.sh deploy outclaw-web"
    echo "  ./force_multiplier.sh deploy all"
    echo ""
    exit 0
}

# =============================================================================
# CHECK DEPENDENCIES
# =============================================================================

check_dependencies() {
    local missing=0
    
    echo ""
    bold "Checking dependencies..."
    echo ""
    
    # Check Python
    if command -v python3 &> /dev/null; then
        success "Python 3: $(python3 --version 2>&1)"
    else
        error "Python 3: NOT FOUND"
        missing=$((missing + 1))
    fi
    
    # Check pip
    if command -v pip3 &> /dev/null; then
        success "pip: $(pip3 --version 2>&1)"
    else
        error "pip: NOT FOUND"
        missing=$((missing + 1))
    fi
    
    # Check Git
    if command -v git &> /dev/null; then
        success "Git: $(git --version 2>&1)"
    else
        error "Git: NOT FOUND"
        missing=$((missing + 1))
    fi
    
    # Check gh CLI
    if command -v gh &> /dev/null; then
        success "GitHub CLI: $(gh --version 2>&1)"
    else
        error "GitHub CLI: NOT FOUND (install: https://cli.github.com/)"
        missing=$((missing + 1))
    fi
    
    # Check Fly.io CLI
    if command -v flyctl &> /dev/null; then
        success "Fly.io CLI: $(flyctl --version 2>&1)"
    else
        warning "Fly.io CLI: NOT FOUND (install: https://fly.io/docs/hands-on/install-flyctl/)"
    fi
    
    # Check Docker
    if command -v docker &> /dev/null; then
        success "Docker: $(docker --version 2>&1)"
    else
        warning "Docker: NOT FOUND (install: https://docs.docker.com/get-docker/)"
    fi
    
    # Check Streamlit
    if python3 -c "import streamlit" 2>/dev/null; then
        success "Streamlit: $(python3 -c "import streamlit; print(streamlit.__version__)" 2>/dev/null)"
    else
        warning "Streamlit: NOT INSTALLED (install: pip install streamlit)"
    fi
    
    echo ""
    
    if [ $missing -gt 0 ]; then
        error "Missing $missing critical dependencies. Please install them first."
        exit 1
    fi
}

# =============================================================================
# CHECK AUTHENTICATION
# =============================================================================

check_auth() {
    echo ""
    bold "Checking authentication..."
    echo ""
    
    # Check GitHub
    if gh auth status &> /dev/null; then
        local gh_user=$(gh auth status 2>/dev/null | grep -oP 'Logged in to github\.com account \K[^\s]+' || echo "unknown")
        success "GitHub: Logged in as $gh_user"
    else
        error "GitHub: NOT AUTHENTICATED (run: gh auth login)"
        exit 1
    fi
    
    # Check Fly.io
    if command -v flyctl &> /dev/null; then
        if flyctl auth whoami &> /dev/null; then
            local fly_user=$(flyctl auth whoami 2>/dev/null)
            success "Fly.io: Logged in as $fly_user"
        else
            error "Fly.io: NOT AUTHENTICATED (run: flyctl auth login)"
            exit 1
        fi
    else
        warning "Fly.io: CLI not installed, skipping"
    fi
    
    echo ""
}

# =============================================================================
# DEPLOY OUTCLAW API
# =============================================================================

deploy_outclaw_api() {
    show_section
    bold "Deploying OutcLaw API to Fly.io..."
    echo ""
    
    cd "$OUTCLAW_DIR/OutCLaw_Main"
    
    # Check if already deployed
    if flyctl apps list | grep -q "outclaw-api"; then
        warning "OutcLaw API app already exists. Updating..."
        flyctl deploy --app outclaw-api
    else
        # Create new app
        flyctl apps create --name outclaw-api
        flyctl deploy --app outclaw-api
    fi
    
    # Get URL
    local url=$(flyctl apps list --json | python3 -c "import sys, json; data=json.load(sys.stdin); app=[a for a in data if a['name']=='outclaw-api'][0]; print(f\"https://{app.get('host', app['name']+'.fly.dev')}\")" 2>/dev/null || echo "https://outclaw-api.fly.dev")
    
    success "OutcLaw API deployed to: $url"
    echo ""
}

# =============================================================================
# DEPLOY OUTCLAW WEB (STREAMLIT)
# =============================================================================

deploy_outclaw_web() {
    show_section
    bold "Deploying OutcLaw Web Interface to Fly.io..."
    echo ""
    
    cd "$OUTCLAW_DIR"
    
    # Check if Dockerfile exists, if not create one
    if [ ! -f Dockerfile ]; then
        info "Creating Dockerfile for Streamlit..."
        cat > Dockerfile << 'EOF'
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Install OutcLaw and OutCLaw_Main
COPY OutCLaw_Main /app/OutCLaw_Main
COPY outclaw_web.py /app/

WORKDIR /app

EXPOSE 8501

CMD ["streamlit", "run", "outclaw_web.py", "--server.port=8501", "--server.address=0.0.0.0"]
EOF
        success "Dockerfile created"
    fi
    
    # Check if requirements.txt exists
    if [ ! -f requirements.txt ]; then
        info "Creating requirements.txt..."
        echo "streamlit" > requirements.txt
        echo "PyPDF2" >> requirements.txt
        success "requirements.txt created"
    fi
    
    # Deploy
    if flyctl apps list | grep -q "outclaw-web"; then
        warning "OutcLaw Web app already exists. Updating..."
        flyctl deploy --app outclaw-web
    else
        flyctl apps create --name outclaw-web
        flyctl deploy --app outclaw-web
    fi
    
    local url=$(flyctl apps list --json | python3 -c "import sys, json; data=json.load(sys.stdin); app=[a for a in data if a['name']=='outclaw-web'][0]; print(f\"https://{app.get('host', app['name']+'.fly.dev')}\")" 2>/dev/null || echo "https://outclaw-web.fly.dev")
    
    success "OutcLaw Web deployed to: $url"
    echo ""
}

# =============================================================================
# DEPLOY USING PRODUCT LAUNCH ENGINE
# =============================================================================

deploy_with_ple() {
    local project_name=$1
    local product_name=$2
    local target=${3:-fly.io}
    
    show_section
    bold "Deploying $project_name using Product Launch Engine..."
    echo ""
    
    cd "$PLE_DIR"
    
    python3 << EOF
import sys
sys.path.insert(0, '$PLE_DIR')
from engine import LaunchEngine

engine = LaunchEngine()

# Generate config
config = engine.generate_config(
    '$WORKZ_DIR/$project_name',
    '$product_name',
    '$target',
    'saas'
)

print("Configuration generated:")
print(f"  Product: {config.get('product_name')}")
print(f"  Target: {config.get('target')}")
print(f"  Tier: {config.get('tier')}")

# Package
print("\nPackaging...")
try:
    package_path = engine.package('$WORKZ_DIR/$project_name', config)
    print(f"  Package: {package_path}")
    
    # Deploy
    print("\nDeploying...")
    result = engine.deploy(package_path, config)
    
    if result.get('success'):
        print(f"\n✓ Deployment successful!")
        print(f"  URL: {result.get('url', 'Check Fly.io dashboard')}")
    else:
        print(f"\n✗ Deployment failed: {result.get('error', 'Unknown error')}")
        sys.exit(1)
        
except Exception as e:
    print(f"\n✗ Error: {e}")
    sys.exit(1)
EOF
    
    echo ""
}

# =============================================================================
# STATUS CHECK
# =============================================================================

check_status() {
    show_section
    bold "Deployment Status Check"
    echo ""
    
    if command -v flyctl &> /dev/null; then
        echo "Fly.io Applications:"
        echo "------------------"
        flyctl apps list 2>/dev/null || echo "  No Fly.io apps found"
        echo ""
        
        # Check app status
        for app in outclaw-api outclaw-web vertical-ai equinex payment; do
            if flyctl apps list | grep -q "$app"; then
                local status=$(flyctl apps list --json 2>/dev/null | python3 -c "import sys, json; data=json.load(sys.stdin); app=[a for a in data if a['name']=='$app']; print(app[0].get('status', 'unknown') if app else 'not found')" 2>/dev/null || echo "unknown")
                local url=$(flyctl apps list --json 2>/dev/null | python3 -c "import sys, json; data=json.load(sys.stdin); app=[a for a in data if a['name']=='$app']; print(f\"https://{app[0].get('host', app[0]['name']+'.fly.dev')}\" if app else 'N/A')" 2>/dev/null || echo "N/A")
                echo "  $app: $status ($url)"
            else
                echo "  $app: not deployed"
            fi
        done
    else
        warning "Fly.io CLI not installed. Cannot check status."
    fi
    
    echo ""
    
    # GitHub Repos
    echo "GitHub Repositories:"
    echo "-------------------"
    for repo in OutcLaw Product-Launch-Engine vibe-sync-skill The-Werkz; do
        if gh repo view BleakNarratives/$repo &> /dev/null; then
            local url="https://github.com/BleakNarratives/$repo"
            success "$repo: $url"
        else
            error "$repo: NOT FOUND"
        fi
    done
    
    echo ""
}

# =============================================================================
# CLEANUP
# =============================================================================

cleanup() {
    show_section
    bold "Cleaning up deployments..."
    echo ""
    
    if command -v flyctl &> /dev/null; then
        for app in outclaw-api outclaw-web vertical-ai equinex payment; do
            if flyctl apps list | grep -q "$app"; then
                info "Removing $app..."
                flyctl apps destroy --yes $app 2>/dev/null || warning "Failed to remove $app"
            fi
        done
        success "Cleanup complete"
    else
        error "Fly.io CLI not installed. Cannot cleanup."
    fi
    
    echo ""
}

# =============================================================================
# UPDATE ALL REPOS
# =============================================================================

update_repos() {
    show_section
    bold "Updating all GitHub repositories..."
    echo ""
    
    cd "$WORKZ_DIR"
    
    for repo in OutcLaw Product-Launch-Engine vibe-sync The-Werkz; do
        if [ -d "$repo" ]; then
            cd "$repo"
            if git remote -v | grep -q "BleakNarratives/$repo"; then
                info "Updating $repo..."
                git pull origin master 2>/dev/null || warning "Failed to update $repo"
                cd ..
            fi
        fi
    done
    
    success "All repositories updated"
    echo ""
}

# =============================================================================
# TEST DEPLOYMENTS
# =============================================================================

test_deployments() {
    show_section
    bold "Testing all deployments..."
    echo ""
    
    if command -v flyctl &> /dev/null; then
        for app in outclaw-api outclaw-web; do
            if flyctl apps list | grep -q "$app"; then
                local url=$(flyctl apps list --json 2>/dev/null | python3 -c "import sys, json; data=json.load(sys.stdin); app=[a for a in data if a['name']=='$app'][0]; print(f\"https://{app.get('host', app['name']+'.fly.dev')}\")" 2>/dev/null || echo "https://$app.fly.dev")
                
                info "Testing $app at $url..."
                if curl -s --head --request GET "$url" | grep -q "200 OK"; then
                    success "$app: HEALTHY"
                else
                    error "$app: UNHEALTHY or not responding"
                fi
            else
                warning "$app: Not deployed"
            fi
        done
    else
        error "Fly.io CLI not installed. Cannot test."
    fi
    
    echo ""
}

# =============================================================================
# INTERACTIVE MODE
# =============================================================================

interactive_mode() {
    show_header
    echo ""
    
    check_dependencies
    check_auth
    
    echo ""
    show_section
    bold "SELECT AN ACTION:"
    echo ""
    echo "  1) Deploy a project"
    echo "  2) Deploy ALL projects"
    echo "  3) Check deployment status"
    echo "  4) Test deployments"
    echo "  5) Update all repositories"
    echo "  6) Clean up deployments"
    echo "  7) Show help"
    echo "  8) Exit"
    echo ""
    
    read -p "Select option (1-8): " choice
    
    case $choice in
        1)
            echo ""
            echo "Available projects:"
            echo "  1) OutcLaw API"
            echo "  2) OutcLaw Web (Streamlit)"
            echo "  3) Vertical AI Boardroom"
            echo "  4) EquiNex Dashboard"
            echo "  5) Payment System"
            echo ""
            read -p "Select project (1-5): " project_choice
            
            case $project_choice in
                1) deploy_outclaw_api ;;
                2) deploy_outclaw_web ;;
                3) deploy_with_ple "Official-Vertical-AI-Boardroom" "vertical-ai" ;;
                4) deploy_with_ple "EquiNex-Universal-Dashboard" "equinex" ;;
                5) deploy_with_ple "payment_system" "payment" ;;
                *) error "Invalid selection";;
            esac
            ;;
        2)
            deploy_outclaw_api
            deploy_outclaw_web
            deploy_with_ple "Official-Vertical-AI-Boardroom" "vertical-ai"
            deploy_with_ple "EquiNex-Universal-Dashboard" "equinex"
            deploy_with_ple "payment_system" "payment"
            ;;
        3) check_status ;;
        4) test_deployments ;;
        5) update_repos ;;
        6) cleanup ;;
        7) show_help ;;
        8) exit 0 ;;
        *) error "Invalid option";;
    esac
    
    echo ""
    read -p "Press Enter to continue..." _
    interactive_mode
}

# =============================================================================
# MAIN ENTRY POINT
# =============================================================================

main() {
    show_header
    echo ""
    
    # Check if arguments provided
    if [ $# -eq 0 ]; then
        interactive_mode
    else
        case $1 in
            deploy)
                if [ $# -lt 2 ]; then
                    error "Usage: $0 deploy <project>"
                    show_help
                fi
                case $2 in
                    outclaw) deploy_outclaw_api ;;
                    outclaw-api) deploy_outclaw_api ;;
                    outclaw-web) deploy_outclaw_web ;;
                    vertical-ai) deploy_with_ple "Official-Vertical-AI-Boardroom" "vertical-ai" ;;
                    equinex) deploy_with_ple "EquiNex-Universal-Dashboard" "equinex" ;;
                    payment) deploy_with_ple "payment_system" "payment" ;;
                    all)
                        deploy_outclaw_api
                        deploy_outclaw_web
                        deploy_with_ple "Official-Vertical-AI-Boardroom" "vertical-ai"
                        deploy_with_ple "EquiNex-Universal-Dashboard" "equinex"
                        deploy_with_ple "payment_system" "payment"
                        ;;
                    *) error "Unknown project: $2"; show_help ;;
                esac
                ;;
            status) check_status ;;
            cleanup) cleanup ;;
            test) test_deployments ;;
            update) update_repos ;;
            help|--help|-h) show_help ;;
            *) show_help ;;
        esac
    fi
}

# Run main function
main "$@"
