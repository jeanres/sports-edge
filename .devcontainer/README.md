# SportsEdge Development Container

This devcontainer provides a complete development environment for the SportsEdge Rails application.

## What's Included

- **Ruby 3.4.6** - Latest Ruby version matching production
- **PostgreSQL 16** - Database server for development
- **Redis 7** - For caching and background jobs
- **VS Code Extensions** - Ruby LSP, Tailwind CSS, and other helpful extensions

## Getting Started

1. **Prerequisites:**
   - [VS Code](https://code.visualstudio.com/)
   - [Docker Desktop](https://www.docker.com/products/docker-desktop/)
   - [Dev Containers Extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

2. **Open in Dev Container:**
   - Open this project in VS Code
   - Press `Cmd+Shift+P` (macOS) or `Ctrl+Shift+P` (Windows/Linux)
   - Type "Dev Containers: Reopen in Container"
   - Wait for the container to build and start

3. **Setup will run automatically:**
   - `bin/setup` - Installs gems and sets up the app
   - `bin/rails db:prepare` - Sets up the database

## Development Workflow

The devcontainer automatically:
- ✅ Installs Ruby gems with Bundler
- ✅ Sets up PostgreSQL database
- ✅ Configures Redis for caching
- ✅ Forwards ports (3000 for Rails, 5432 for PostgreSQL)
- ✅ Installs helpful VS Code extensions

## Available Services

- **Rails Server:** `bin/rails server` (accessible at http://localhost:3000)
- **Rails Console:** `bin/rails console`
- **Background Jobs:** `bin/rails solid_queue:start`
- **Database Console:** `bin/rails dbconsole`

## Environment

The devcontainer uses:
- PostgreSQL instead of SQLite (matching production)
- Development-specific environment variables
- Solid Cable for Action Cable (real-time features)

## Ports

- **3000** - Rails application server
- **5432** - PostgreSQL database
- **6379** - Redis server

## Database

The development database is automatically configured to use PostgreSQL when running in the devcontainer. When running locally without the devcontainer, it falls back to SQLite.

## Troubleshooting

- **Container won't start:** Make sure Docker Desktop is running
- **Database issues:** Try rebuilding the container (`Dev Containers: Rebuild Container`)
- **Port conflicts:** Make sure ports 3000, 5432, and 6379 aren't being used by other applications