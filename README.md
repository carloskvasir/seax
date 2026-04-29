SEAX Minimal Terminal OS
========================

SEAX is a distro-agnostic terminal operating layer that unifies tooling,
shell UX, and project environments across Linux and macOS. It focuses on a
minimal, sharp CLI that abstracts package managers, runtime versions, and
secret injection into one consistent interface.

Status
------
This repository currently holds the product specification and project
direction. Implementation begins with a bootstrap script and a minimal
CLI wrapper.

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

Roadmap (Draft)
--------------
1. Bootstrap script: install zsh, git, mise, fzf, eza/exa, bat.
2. CLI MVP: detect distro, map to native package manager.
3. Project templates: `.mise.toml` for common stacks.
4. Observability hooks for SRE tooling.

Getting Started (Planned)
-------------------------
This section will document the first install command and minimum system
requirements once the bootstrap script is available.

Quickstart (Planned)
--------------------
```sh
curl -fsSL https://example.com/seax/install.sh | sh
```

License
-------
Mozilla Public License 2.0. See LICENSE.
