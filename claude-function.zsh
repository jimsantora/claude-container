#!/usr/bin/env zsh
# Claude Code Docker Function
# This function starts Claude Code in a Docker container, auto-starting the container if needed.
#
# Usage:
#   1. Source this file in your .zshrc:
#      source /path/to/claude-function.zsh
#
#   2. OR copy the claude-container() function below into your .zshrc
#
#   3. Then run: claude-container [options]
#
# Environment variables (optional):
#   CLAUDE_COMPOSE_DIR  - Directory containing docker-compose.yml (required, or use default below)
#   CLAUDE_CONFIG_DIR   - Where Claude config is persisted (default: ~/.claude-container)
#   WORKSPACE_DIR       - Directory to mount as /workspace in container (default: current directory)
#   TZ                  - Timezone for the container (default: UTC)
#   CLAUDE_CODE_VERSION - Version of Claude Code to install (default: latest)

claude-container() {
    # Configuration variables with defaults
    local CLAUDE_COMPOSE_DIR="${CLAUDE_COMPOSE_DIR:-$HOME/src/github.com/jimsantora/claude-container}"
    local CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude-container}"
    local WORKSPACE_DIR="${WORKSPACE_DIR:-.}"
    local TZ="${TZ:-UTC}"
    local CLAUDE_CODE_VERSION="${CLAUDE_CODE_VERSION:-latest}"
    local CONTAINER_NAME="claude-code"

    # Resolve workspace directory to absolute path
    WORKSPACE_DIR="$(cd "${WORKSPACE_DIR}" && pwd)"

    # Detect docker compose command (modern vs legacy)
    local COMPOSE_CMD
    if command -v docker-compose &> /dev/null; then
        COMPOSE_CMD="docker-compose"
    else
        COMPOSE_CMD="docker compose"
    fi

    # Function to start the container
    start_container() {
        echo "Starting container..."
        # Create config directory if it doesn't exist
        mkdir -p "${CLAUDE_CONFIG_DIR}"

        # Export variables for docker-compose
        export CLAUDE_CONFIG_DIR
        export WORKSPACE_DIR
        export TZ
        export CLAUDE_CODE_VERSION

        echo "  Workspace: ${WORKSPACE_DIR} -> /workspace (in container)"
        echo "  Config: ${CLAUDE_CONFIG_DIR} -> /home/node/.claude (in container)"

        ${COMPOSE_CMD} -f "${CLAUDE_COMPOSE_DIR}/docker-compose.yml" up -d
        sleep 2
    }

    # Check if container is running
    echo "Starting Claude Code..."
    if docker ps -q -f name="${CONTAINER_NAME}" &> /dev/null && [ -n "$(docker ps -q -f name="${CONTAINER_NAME}")" ]; then
        # Container is running, check if workspace has changed
        local current_workspace=$(docker inspect "${CONTAINER_NAME}" --format '{{range .Mounts}}{{if eq .Destination "/workspace"}}{{.Source}}{{end}}{{end}}')

        if [ "${current_workspace}" != "${WORKSPACE_DIR}" ]; then
            echo "Workspace directory has changed:"
            echo "  Current: ${current_workspace}"
            echo "  Desired: ${WORKSPACE_DIR}"
            echo "Restarting container with new workspace..."

            # Export variables for docker-compose
            export CLAUDE_CONFIG_DIR
            export WORKSPACE_DIR
            export TZ
            export CLAUDE_CODE_VERSION

            ${COMPOSE_CMD} -f "${CLAUDE_COMPOSE_DIR}/docker-compose.yml" down
            start_container
        fi

        # Exec into the container
        docker exec -it "${CONTAINER_NAME}" claude
    else
        # Container is not running, start it
        echo "Container is not running."
        start_container
        docker exec -it "${CONTAINER_NAME}" claude
    fi
}

# If script is sourced, the function is now available
# If you copied this to your .zshrc, just copy the claude-container() function above
