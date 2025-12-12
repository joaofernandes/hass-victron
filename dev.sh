#!/bin/bash
# Development helper script for Victron integration Docker environment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

show_help() {
    cat << EOF
Victron Integration Development Helper

Usage: ./dev.sh [command]

Commands:
  start       Start the development environment
  stop        Stop the development environment
  restart     Restart the development environment
  logs        Show logs (follows in real-time)
  logs-all    Show all logs (not following)
  shell       Open a shell inside the container
  clean       Stop and remove all containers and volumes
  status      Show status of containers
  help        Show this help message

Examples:
  ./dev.sh start                # Start Home Assistant
  ./dev.sh logs                 # Follow logs in real-time
  ./dev.sh restart              # Apply code changes
  ./dev.sh clean                # Complete cleanup

EOF
}

check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi

    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        print_error "Docker Compose is not installed. Please install Docker Compose first."
        exit 1
    fi
}

# Detect docker-compose command (v1 vs v2)
DOCKER_COMPOSE="docker-compose"
if ! command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
fi

start_env() {
    print_info "Starting Victron development environment..."

    # Create directories if they don't exist
    mkdir -p dev-config dev-logs

    $DOCKER_COMPOSE up -d

    print_success "Development environment started!"
    print_info "Access Home Assistant at: http://localhost:8123"
    print_info "Run './dev.sh logs' to view logs"
}

stop_env() {
    print_info "Stopping development environment..."
    $DOCKER_COMPOSE stop
    print_success "Development environment stopped"
}

restart_env() {
    print_info "Restarting development environment..."
    $DOCKER_COMPOSE restart
    print_success "Development environment restarted"
    print_info "Changes to the integration code should now be active"
}

show_logs() {
    print_info "Showing logs (Ctrl+C to exit)..."
    $DOCKER_COMPOSE logs -f homeassistant
}

show_all_logs() {
    $DOCKER_COMPOSE logs homeassistant
}

open_shell() {
    print_info "Opening shell in Home Assistant container..."
    $DOCKER_COMPOSE exec homeassistant /bin/bash
}

clean_env() {
    print_error "WARNING: This will remove all containers and delete configuration data!"
    read -p "Are you sure? (yes/no): " -r
    echo
    if [[ $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
        print_info "Cleaning up..."
        $DOCKER_COMPOSE down -v
        rm -rf dev-config/.storage dev-config/*.db* dev-logs/*
        print_success "Environment cleaned"
    else
        print_info "Cleanup cancelled"
    fi
}

show_status() {
    print_info "Container status:"
    $DOCKER_COMPOSE ps
    echo
    print_info "To see detailed logs, run: ./dev.sh logs"
}

# Main script
check_docker

case "${1:-}" in
    start)
        start_env
        ;;
    stop)
        stop_env
        ;;
    restart)
        restart_env
        ;;
    logs)
        show_logs
        ;;
    logs-all)
        show_all_logs
        ;;
    shell)
        open_shell
        ;;
    clean)
        clean_env
        ;;
    status)
        show_status
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Unknown command: ${1:-}"
        echo
        show_help
        exit 1
        ;;
esac
