# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Docker-based development environment for running Claude Code with persistent configuration. It's based on Anthropic's official devcontainer but packaged for standalone use via docker-compose.

## Architecture

### Core Components

- **Dockerfile**: Defines the container image based on `node:20` with development tools (git, gh, fzf, vim, zsh with Oh My Zsh, git-delta, network utilities). Configured for zsh history persistence.
- **docker-compose.yml**: Orchestrates the container with three volume mounts:
  - `${CLAUDE_CONFIG_DIR:-~/.claude-container}:/home/node/.claude` - Persists Claude configuration between sessions
  - `${WORKSPACE_DIR:-.}:/workspace` - Mounts the workspace directory (configurable, defaults to current directory)
  - `claude-history:/commandhistory` - Persists zsh command history
- **Makefile**: Provides convenience commands for container management with zsh as the default shell

### Key Design Decisions

1. **No default CMD**: The Dockerfile does not specify a default command, preventing the container from running unnecessarily when not in interactive mode. The docker-compose.yml uses `stdin_open: true` and `tty: true` to keep the container alive for interactive use.

2. **Config Persistence**: Claude's API key and settings are stored in `/home/node/.claude` inside the container, which maps to `~/.claude-container` on the host by default. This eliminates the need to re-initialize Claude on every container restart.

3. **Flexible Configuration**: All build-time and runtime variables (TZ, CLAUDE_CODE_VERSION, CLAUDE_CONFIG_DIR, WORKSPACE_DIR) can be overridden via Makefile arguments or environment variables.

4. **Version-specific Image Tags**: The container image is tagged as `claude-code:${CLAUDE_CODE_VERSION}` to allow multiple versions to coexist without overwriting each other.

5. **Zsh as Default Shell**: Zsh is used throughout for consistency - in container sessions, Makefile commands, and history persistence.

## Common Commands

### Container Management

```bash
# Build the container image
make build

# Start Claude Code (auto-starts container if needed)
make claude

# Open a zsh shell in the running container
make shell

# Start container in background
make run

# Stop container
make stop

# View logs
make logs

# Restart container
make restart

# Check container status
make status
```

### Building with Custom Options

```bash
# Build with specific Claude Code version
make build CLAUDE_CODE_VERSION=0.1.2

# Build with custom timezone
make build TZ=America/New_York

# Rebuild without cache
make rebuild
```

### Running with Custom Config

```bash
# Use custom config directory
make claude CLAUDE_CONFIG_DIR=/path/to/config

# Or set as environment variable
export CLAUDE_CONFIG_DIR=~/my-claude-config
make claude
```

### Cleanup

```bash
# Remove container (preserves volumes and config)
make clean

# Remove container and volumes (prompts before removing config)
make clean-all
```

## Configuration Variables

The Makefile exposes these configurable variables:

- `CLAUDE_CONFIG_DIR` - Where Claude config is persisted (default: `~/.claude-container`)
- `WORKSPACE_DIR` - Directory to mount as `/workspace` in container (default: `.` - current directory)
- `TZ` - Timezone for the container (default: `UTC`)
- `CLAUDE_CODE_VERSION` - Version of Claude Code to install (default: `latest`)
- `CONTAINER_NAME` - Docker container name (fixed: `claude-code`)

## Working Inside the Container

When you run `make shell` or `make claude`, you're working as the `node` user in `/workspace`, which is mounted from the current directory on the host. Any file changes are immediately reflected on both sides.

The container includes:
- Node.js v20 with npm
- Git and GitHub CLI (gh)
- Vim and nano editors
- Zsh with Oh My Zsh and fzf integration
- git-delta for better diffs
- Network utilities (iptables, ipset, dnsutils)
