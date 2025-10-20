# Claude Code Docker Container

A dockerized environment for running [Claude Code](https://github.com/anthropics/claude-code) with persistent configuration between sessions.

## Features

- 🔒 **Persistent Configuration** - Claude settings saved between container restarts
- 🛠️ **Pre-configured Development Tools** - git, gh, fzf, vim, nano, and more
- 🐚 **Zsh with Oh My Zsh** - Modern shell with plugins and themes
- 📝 **Command History** - Persistent bash/zsh history across sessions
- 🎯 **Simple Makefile** - Easy container management

## Prerequisites

- Docker installed ([Get Docker](https://docs.docker.com/get-docker/))
- Docker Compose (included with Docker Desktop, or install separately)
- Anthropic API key

## Quick Start

1. **Build the container:**
   ```bash
   make build
   ```

2. **Start Claude Code:**
   ```bash
   make claude
   ```

   This will automatically start the container (if not running) and launch Claude Code.

3. **Initialize Claude** (first time only):

   When prompted, enter your Anthropic API key. This configuration will persist between sessions in `~/.claude-container`.

That's it! Your Claude configuration is now saved and will be available next time you run `make claude`.

## Available Commands

View all available commands:
```bash
make help
```

### Common Commands

| Command | Description |
|---------|-------------|
| `make build` | Build the Docker image |
| `make claude` | Start Claude (auto-starts container if needed) |
| `make shell` | Open a zsh shell in the container |
| `make run` | Start the container in background |
| `make stop` | Stop the container |
| `make logs` | View container logs (follow mode) |
| `make restart` | Restart the container |
| `make rebuild` | Rebuild image without cache |
| `make clean` | Remove container (keeps config) |
| `make clean-all` | Remove container and all volumes |
| `make status` | Show container status |

## Configuration

### Custom Config Directory

By default, Claude's configuration is stored in `~/.claude-container`. To use a different location:

```bash
make run CLAUDE_CONFIG_DIR=/path/to/your/config
```

Or export it to make it permanent for your session:
```bash
export CLAUDE_CONFIG_DIR=/path/to/your/config
make claude
```

### Custom Workspace Directory

By default, the current directory is mounted as `/workspace` in the container. To mount a different directory:

```bash
make run WORKSPACE_DIR=/path/to/your/project
```

Or set it for your session:
```bash
export WORKSPACE_DIR=/path/to/your/project
make claude
```

### Timezone

Set your timezone:
```bash
make build TZ=America/New_York
make run TZ=America/New_York
```

### Claude Code Version

Install a specific version:
```bash
make build CLAUDE_CODE_VERSION=0.1.2
```

## Examples

### Basic Usage

```bash
# First time setup
make build
make claude
# Enter your API key when prompted

# Subsequent uses - just run Claude!
make claude
```

### Working with Files

```bash
# Open a shell to work with files in /workspace
make shell

# The current directory is mounted at /workspace
# Any changes you make are reflected on your host
```

### Using Git

The container includes git and GitHub CLI:

```bash
make shell

# Git is pre-configured
git status
git commit -m "your message"

# GitHub CLI is available
gh pr list
gh issue create
```

### Development Workflow

```bash
# Start the container
make run

# Work with Claude
make claude

# In another terminal, view logs
make logs

# When done
make stop
```

### Custom Configuration

```bash
# Use a project-specific config directory
make claude CLAUDE_CONFIG_DIR=./project-claude-config

# Mount a different project directory as workspace
make claude WORKSPACE_DIR=/home/user/my-project

# Set all config via environment
export CLAUDE_CONFIG_DIR=~/.my-claude-config
export WORKSPACE_DIR=/home/user/projects
export TZ=Europe/London
export CLAUDE_CODE_VERSION=latest

make build
make claude
```

## Directory Structure

```
.
├── Dockerfile           # Container definition
├── docker-compose.yml   # Docker Compose configuration
├── Makefile            # Management commands
└── README.md           # This file
```

## Data Persistence

The following data persists between container sessions:

- **Claude Configuration**: `~/.claude-container` (host) → `/home/node/.claude` (container)
- **Workspace**: Current directory or `$WORKSPACE_DIR` → `/workspace` (container)
- **Command History**: Docker volume `claude-history` for zsh history

## Troubleshooting

### Container won't start
```bash
# Check container status
make status

# View logs for errors
make logs

# Rebuild from scratch
make clean
make rebuild
make run
```

### Lost API key or need to reconfigure
```bash
# Remove the config directory
rm -rf ~/.claude-container

# Or use clean-all and confirm deletion
make clean-all

# Restart Claude
make claude
```

### Permission issues
```bash
# Ensure config directory has correct permissions
chmod 755 ~/.claude-container

# Or use a different directory
make claude CLAUDE_CONFIG_DIR=~/claude-config
```

### Docker Compose command not found

The Makefile auto-detects whether you have `docker-compose` (legacy) or `docker compose` (modern). If neither works:

```bash
# Install Docker Compose plugin
sudo apt-get install docker-compose-plugin

# Or use docker-compose standalone
sudo apt-get install docker-compose
```

## Included Tools

- **Shell**: zsh with Oh My Zsh, fzf
- **Version Control**: git, gh (GitHub CLI), git-delta
- **Editors**: vim, nano
- **Utilities**: less, jq, man, unzip
- **Network Tools**: iptables, ipset, iproute2, dnsutils
- **Node.js**: v20 with npm

## Contributing

This setup is based on [Anthropic's official devcontainer](https://github.com/anthropics/claude-code/tree/main/.devcontainer).

Feel free to customize the Dockerfile and docker-compose.yml for your needs.

## License

This container configuration is provided as-is for use with Claude Code.
