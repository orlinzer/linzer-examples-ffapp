# Linzer Examples Full Featured Application

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

Full-featured reference application showcasing common production application engineering practices across architecture, testing, security, observability, CI/CD, and developer experience.

## Status

**SDLC Stages 1–3 Complete & Verified** in [`docs/`](./docs/) — [SDLC Workflow](./docs/workflow/sdlc.md) (Phase 1 **Waterfall** through first `v1.0.0` Maintenance -> Phase 2 **Agile** 2-week sprints), [Planning](./docs/plans/README.md), [Requirements (`195` IDs)](./docs/requirements/README.md), and [System Design (`70` `DES-*` specs, `100%` traceability, zero undecided choices)](./docs/design/README.md) are locked and verified — ready for **SDLC Stage 4 (Implementation)** across the 7 submodules (`-gw`, `-bl`, `-shared`, `-web`, `-desktop`, `-mobile`, `-deploy`).

## Quick Commands (`./run.sh`)

All repository scripts execute through the root POSIX `./run.sh` wrapper (see [Scripts Convention](./docs/workflow/scripts-convention.md)):

```sh
./run.sh help          # Discover all available commands in scripts/
./run.sh version       # Print current version from VERSION.txt
./run.sh validate-md   # Check Markdown formatting with Prettier
./run.sh validate-sh   # Verify POSIX shell syntax across run.sh and scripts/*.sh
```

## License

This project is licensed under the [MIT License](./LICENSE).
