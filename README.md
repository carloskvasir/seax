SEAX Minimal Terminal OS
========================

SEAX is a distro-agnostic terminal operating layer that unifies tooling,
shell UX, and project environments across Linux and macOS. It focuses on a
minimal, sharp CLI that abstracts package managers, runtime versions, and
secret injection into one consistent interface.

Status
------
**Phase 1: Bootstrap** ✓ Complete
- Bootstrap script (`scripts/install.sh`) for zsh, git, mise, fzf, eza, bat
- Shell configuration foundation (`.zshrc`, `.bashrc` bootstrap)
- SEAX config directories and mise integration

**Phase 2: CLI SEAX** 🔧 In Progress
- Go-based CLI framework (Cobra)
- Distro detection engine (`internal/distro`)
- Package manager abstraction (`internal/pm`)
- Core commands: `install`, `sync`, `ssh`, `info`

Goals
-----
- Install once, run anywhere (Debian, Arch, Alpine, macOS).
- One CLI (`seax`) for install, sync, and environment activation.
- Unified shell UX for zsh and bash with shared history and aliases.
- Secure, zero-persistence secret handling via runtime injection.

Non-goals
---------
- Replace the host OS or kernel.
- Provide a full GUI or desktop environment.
- Store secrets in plaintext `.env` files.

Core Components
---------------
- `seax` CLI: A universal wrapper for distro-aware package operations.
- `mise`: The orchestration engine for tool versions and project context.
- Shell parity: Minimal bootstrap in `.zshrc` and `.bashrc` with shared
  configuration in `~/.config/seax`.
- Remote parity: `seax ssh` bootstraps remote nodes with the same toolset.

Project Structure
-----------------
```
seax/
├── scripts/
│   └── install.sh           # Phase 1: Bootstrap installer
├── cmd/seax/
│   ├── main.go              # CLI entrypoint
│   └── cli/
│       └── root.go          # Command definitions
├── internal/
│   ├── distro/
│   │   └── distro.go        # OS/distro detection
│   └── pm/
│       └── pm.go            # Package manager abstraction
├── pkg/                     # Future public packages
├── go.mod                   # Go module definition
├── Makefile                 # Build automation
└── project.promt            # Project specification
```

Roadmap (Draft)
---------------
1. ✓ Bootstrap script: install core tools
2. 🔧 CLI MVP: distro detection, package wrapping
3. Project templates: `.mise.toml` for common stacks
4. Observability hooks for SRE tooling
5. Remote node bootstrap via `seax ssh`

Getting Started
===============

Prerequisites
-------------
- macOS, Ubuntu/Debian, Arch Linux, or Alpine Linux
- Bash or Zsh shell

Bootstrap Installation
----------------------
```sh
# Clone the repository
git clone https://github.com/kvasir-io/seax.git
cd seax

# Run the bootstrap script (installs core tools)
./scripts/install.sh

# Restart your shell
exec zsh
```

Building the CLI
----------------
```sh
# Build from source
make build

# Install locally
make install

# Run in development mode
make dev

# Show environment info
make info
```

Quickstart
----------
Once bootstrap is complete:

```sh
# Check SEAX info
seax info

# Install a package (distro-agnostic)
seax install docker

# Sync configuration
seax sync

# SSH with bootstrap
seax ssh --bootstrap user@example.com
```

Development
===========

Setup Development Environment
-----------------------------
```sh
# Install Go 1.22+
brew install go  # macOS
apt-get install golang-go  # Debian/Ubuntu

# Install dependencies
go mod download

# Build
make build

# Run tests
make test

# Format code
make fmt
```

Running Tests
-------------
```sh
make test
```

Linting
-------
```sh
# Install golangci-lint first
brew install golangci-lint

make lint
