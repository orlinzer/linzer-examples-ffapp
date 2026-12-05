# Project Scripts Convention (`./run.sh` & `scripts/`) — Linzer Examples Full Featured Application

This document defines the standardized command-line script convention adopted across **Linzer Examples Full Featured Application** (**Linzer Hub**). Rather than remembering raw shell paths, ad-hoc Docker flags, or scattered tooling invocations, developers, reviewers, CI workflows, and AI coding agents interact with the project through one consistent POSIX wrapper: **`./run.sh <command> [args...]`**.

---

## 1. Overview & Design Goals

- **Single Discoverable Entry Point:** Running `./run.sh` (or `./run.sh help`) dynamically discovers every script in `scripts/` and prints its command name and `# DESC:` summary — never requiring a manually maintained help menu.
- **Directory-Independent Execution:** Every script calculates `ROOT_DIR` dynamically relative to its own file path (`$0`), so running `/path/to/linzer-examples-ffapp/run.sh <cmd>` or `./run.sh <cmd>` works reliably regardless of the caller's working directory.
- **Portable POSIX `/bin/sh`:** All runner scripts target `#!/bin/sh` with `set -eu`, avoiding bashisms so they run uniformly across Ubuntu, Alpine containers, and macOS.
- **Separation of Wrapper vs. Implementation:** Invoke commands **exclusively through `./run.sh <command>`** (never execute `scripts/<command>.sh` directly) so path resolution, argument shifting, and uniform error handling apply consistently.

---

## 2. How `./run.sh` Works

```mermaid
flowchart LR
    Caller["Developer / CI / Agent\n./run.sh <command> [args...]"] --> Entry["run.sh\nResolves SCRIPT_DIR = ./scripts"]
    Entry -->|"<command> empty or help"| Help["scripts/help.sh\nScans scripts/*.sh for # DESC:"]
    Entry -->|"scripts/<command>.sh exists"| Exec["exec sh scripts/<command>.sh [args...]"]
    Entry -->|"Missing command"| Err["Print error to stderr\n-> show scripts/help.sh"]
```

1. **Dispatch (`run.sh`):** Extracts the first argument (`COMMAND`), shifts remaining arguments (`[args...]`), and executes `exec sh "${SCRIPTS_DIR}/${COMMAND}.sh" "$@"` when found.
2. **Self-Documenting Help (`scripts/help.sh`):** Iterates over `"$SCRIPTS_DIR"/*.sh`, extracts `cmd_name` (basename without `.sh`), parses the line starting with `# DESC:`, and renders an aligned table of available commands.
3. **Version Source of Truth (`VERSION.txt`):** Stores the root semantic version (`0.0.1`), read and updated atomically via `./run.sh version` and `./run.sh version-update <ver>`.

---

## 3. Command Usage Guide

> **Always run commands from the repository root (or via path to `run.sh`):**
>
> ```sh
> ./run.sh <command> [args...]
> ```

### 3.1 Active Baseline Commands

| Command              | Usage Example                                         | Description                                                                                                  |
| -------------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| **`help`**           | `./run.sh help`                                       | Dynamically lists all commands in `scripts/` alongside their `# DESC:` summaries.                            |
| **`version`**        | `./run.sh version`                                    | Prints the current project version from root `VERSION.txt`.                                                  |
| **`version-update`** | `./run.sh version-update 0.1.0`                       | Updates the version stored in root `VERSION.txt`.                                                            |
| **`validate-md`**    | `./run.sh validate-md` / `./run.sh validate-md --fix` | Checks (or `--fix` formats) Markdown files across the repository using Prettier.                             |
| **`validate-sh`**    | `./run.sh validate-sh`                                | Runs POSIX syntax validation (`sh -n`) and `shellcheck` (when installed) across `run.sh` and `scripts/*.sh`. |
| **`git-hooks-init`** | `./run.sh git-hooks-init`                             | Configures Git `core.hooksPath` to `.githooks` and marks hook scripts executable.                            |

### 3.2 Planned Implementation Commands (`Stage 1` – `Stage 6`)

As the Docker Compose stack, 7 implementation submodules (`-gw`, `-bl`, `-shared`, `-web`, `-desktop`, `-mobile`, `-deploy`), and operational scripts are introduced during **SDLC Stage 4 (Implementation)**, thin command adapters under `scripts/` expose every workflow uniformly through `./run.sh`:

| Stage           | Command                                     | Purpose                                                                                                                                                                              |
| --------------- | ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `Stage 1`       | `start`, `stop`, `restart`                  | Manage the local Docker Compose stack (`base` or opt-in `--profile observability\|ai\|rtc\|security`).                                                                               |
| `Stage 1`       | `build`, `rebuild`, `clean`                 | Build or cleanly reset local container images and generated workspace artifacts.                                                                                                     |
| `Stage 1`       | `test`, `seed`, `verify-ram`, `deploy-lint` | Run cross-repo test suites, `-bl` 6-persona seeding (`TEC-003`), `<= 2 GB` base RAM verification (`NFR-PERF-002`), and `-deploy` `helm lint` / `kubeconform` validation (`TEC-025`). |
| `Stage 2` / `4` | `rotate-jwks`                               | Execute JWKS signing-key rollover and optional `--break-glass` session revocation (`NFR-SEC-004`, `TEC-015`).                                                                        |
| `Stage 6`       | `backup`, `restore`                         | Execute encrypted `pg_dump` (`age`) backups and `< 60s` automated restore drills (`NFR-REL-003`, `TEC-015`).                                                                         |

---

## 4. Authoring New Scripts (Strict Contract & Template)

Every new script added to `scripts/` must satisfy these rules:

1. **Location & Naming:** Place the file inside `scripts/` using **`kebab-case`** with a `.sh` extension (e.g., `scripts/verify-ram.sh` -> invoked as `./run.sh verify-ram`).
2. **Line 1 — POSIX Shebang:** Must start with `#!/bin/sh`.
3. **Line 2 — `# DESC:` Metadata:** Must declare `# DESC: <brief one-line summary>` so `./run.sh help` displays the command description automatically.
4. **Strict Mode & Dynamic `ROOT_DIR`:** Enable `set -eu` and compute `ROOT_DIR` dynamically instead of assuming the caller's working directory.
5. **Permissions & Validation:** Mark the file executable (`chmod +x scripts/<name>.sh`) and run `./run.sh validate-sh` before committing.

### Standard Script Template

```sh
#!/bin/sh
# DESC: Brief one-line description of what this command does
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
cd "$ROOT_DIR"

# Implement command logic here using "$ROOT_DIR" and "$@"
```
