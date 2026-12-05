# Linzer Examples Full Featured Application

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

Full-featured reference application showcasing common production application engineering practices across architecture, testing, security, observability, CI/CD, and developer experience.

## Status

**Stage 0 (`v0.0.1`) & Stage 1 (`v0.1.0` — Walking Skeleton) Complete & Verified** — [ADRs (`ADR-001`–`008`)](./docs/adr/README.md), [SDLC Workflow](./docs/workflow/sdlc.md), [Planning](./docs/plans/README.md), [Requirements (`195` IDs)](./docs/requirements/README.md), [System Design (`70` `DES-*` specs)](./docs/design/README.md), and the verified Walking Skeleton ([Stage 1 Report](./docs/design/stage-1-verification.md)) are live across all **7 submodules** (`-gw`, `-bl`, `-shared`, `-web`, `-desktop`, `-mobile`, `-deploy`) + root `docker-compose.yml` (`292.59 MiB` live base RSS vs. `2,048 MiB` ceiling) — ready for **Stage 2 (`v0.2.0`)**.

## Quick Commands (`./run.sh`)

All workspace and Compose commands execute through the root POSIX `./run.sh` wrapper (see [Scripts Convention](./docs/workflow/scripts-convention.md)):

```sh
./run.sh help          # Discover all available commands in scripts/
./run.sh version       # Print current version from VERSION.txt
./run.sh start         # Generate dev TLS certs and boot base Compose stack
./run.sh seed          # Run PostgreSQL migrations & idempotent 6-persona seed
./run.sh test          # Verify all 6 TypeScript submodules (-shared, -bl, -gw, -desktop, -mobile, -web)
./run.sh verify-ram    # Enforce <= 2048 MiB live base Compose RSS budget
./run.sh deploy-lint   # Run helm lint --strict & kubeconform -strict on -deploy
./run.sh validate-md   # Check Markdown formatting with Prettier
./run.sh validate-sh   # Verify POSIX shell syntax across run.sh and scripts/*.sh
./run.sh stop          # Stop the Docker Compose stack cleanly
```

## License

This project is licensed under the [MIT License](./LICENSE).
