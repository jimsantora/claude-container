.PHONY: help build run stop clean rebuild logs shell claude

# Configuration variables
CLAUDE_CONFIG_DIR ?= ~/.claude-container
WORKSPACE_DIR ?= .
TZ ?= UTC
CLAUDE_CODE_VERSION ?= latest
CONTAINER_NAME = claude-code

# Detect docker compose command (modern vs legacy)
COMPOSE_CMD := $(shell command -v docker-compose 2> /dev/null)
ifdef COMPOSE_CMD
    COMPOSE = docker-compose
else
    COMPOSE = docker compose
endif

# Export variables for docker-compose
export CLAUDE_CONFIG_DIR
export WORKSPACE_DIR
export TZ
export CLAUDE_CODE_VERSION

# Default target
help: ## Show this help message
	@echo "Claude Code Docker Management"
	@echo ""
	@echo "Configuration:"
	@echo "  CLAUDE_CONFIG_DIR=$(CLAUDE_CONFIG_DIR)"
	@echo "  WORKSPACE_DIR=$(WORKSPACE_DIR)"
	@echo "  TZ=$(TZ)"
	@echo "  CLAUDE_CODE_VERSION=$(CLAUDE_CODE_VERSION)"
	@echo ""
	@echo "Usage: make [target] [VARIABLE=value]"
	@echo ""
	@echo "Targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "Examples:"
	@echo "  make build                                    # Build the image"
	@echo "  make run                                      # Start the container"
	@echo "  make claude                                   # Start claude in the container"
	@echo "  make run CLAUDE_CONFIG_DIR=/custom/path       # Use custom config path"
	@echo "  make run WORKSPACE_DIR=/project/path          # Mount specific directory as workspace"

build: ## Build the Docker image
	@echo "Building Claude Code image..."
	$(COMPOSE) build

run: ## Start the container in detached mode
	@echo "Starting Claude Code container..."
	@echo "  Workspace: $(WORKSPACE_DIR) -> /workspace (in container)"
	@echo "  Config: $(CLAUDE_CONFIG_DIR) -> /home/node/.claude (in container)"
	@mkdir -p $(CLAUDE_CONFIG_DIR)
	$(COMPOSE) up -d
	@echo "Container started. Use 'make shell' to access or 'make claude' to run Claude."

stop: ## Stop the container
	@echo "Stopping Claude Code container..."
	$(COMPOSE) stop

clean: ## Stop and remove containers (preserves volumes by default)
	@echo "Removing Claude Code container..."
	$(COMPOSE) down
	@echo "To also remove volumes and config, run: rm -rf $(CLAUDE_CONFIG_DIR)"

clean-all: ## Stop and remove containers AND volumes
	@echo "Removing Claude Code container and volumes..."
	$(COMPOSE) down -v
	@zsh -c 'read -q "?Also remove config at $(CLAUDE_CONFIG_DIR)? [y/N] "; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		rm -rf $(CLAUDE_CONFIG_DIR); \
		echo "Config directory removed."; \
	fi'

rebuild: ## Rebuild the image without cache
	@echo "Rebuilding Claude Code image (no cache)..."
	$(COMPOSE) build --no-cache

logs: ## View container logs (follow mode)
	$(COMPOSE) logs -f

shell: ## Open a shell in the running container
	@echo "Opening shell in Claude Code container..."
	docker exec -it $(CONTAINER_NAME) zsh

claude: ## Start Claude in the running container
	@echo "Starting Claude Code..."
	@if [ "$$(docker ps -q -f name=$(CONTAINER_NAME))" ]; then \
		docker exec -it $(CONTAINER_NAME) claude; \
	else \
		echo "Container is not running. Starting it now..."; \
		$(MAKE) run; \
		sleep 2; \
		docker exec -it $(CONTAINER_NAME) claude; \
	fi

restart: ## Restart the container
	@echo "Restarting Claude Code container..."
	$(COMPOSE) restart

status: ## Show container status
	@echo "Container status:"
	@docker ps -a -f name=$(CONTAINER_NAME)
