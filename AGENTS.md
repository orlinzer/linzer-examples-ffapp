# AGENTS.md

Operating instructions for AI coding agents working in `linzer-examples-ffapp` (parent repository only).

## Commands

- `./run.sh help` — list available commands
- `./run.sh git-hooks-init` — enable local `.githooks/` (`pre-commit` + `pre-push`)
- `./run.sh validate-sh` — validate parent shell scripts
- `./run.sh test` — run workspace checks

## Rules

- Do not modify the 7 nested submodules from parent harness updates unless explicitly asked.
- Branch from `dev` and open a PR targeting `main`.
