# Dev Container Templates — Project Context

## What this repository is

A collection of five production-quality **VS Code Dev Container** skeletons,
one per language stack: `.NET`, `Elixir`, `Foundry`, `Python`, `Rust`.

Each skeleton contains exactly four files:

```
templates/<stack>/
  Dockerfile        # Four-layer build (OS base → runtime → deps → compiler)
  devcontainer.json # Dev-only tooling as features; extensions via customizations
  Makefile          # Consistent 7-target interface (help build run test lint format clean)
  README.md         # Prerequisites, quick start, per-file rationale, make targets
```

The root also contains a top-level `Makefile`, a root `README.md`, and a
`.devcontainer/` for the meta-project itself.

## Dockerfile layer strategy

| Layer | Purpose                          | Ships to production? |
| ----- | -------------------------------- | -------------------- |
| 1     | OS base                          | Yes                  |
| 2     | Runtime                          | Yes                  |
| 3     | Runtime dependencies & utilities | Yes                  |
| 4     | Compiler / Interpreter           | No                   |

Rules:

- Order by change frequency — least volatile first
- `--mount=type=cache` on every package manager cache directive
- **No dev tooling in the Dockerfile at all** — linters, formatters, language servers,
  debuggers all go in `devcontainer.json` as features

Per-stack base images:
| Stack   | Runtime base                                 | Compiler layer                    |
|---------|----------------------------------------------|-----------------------------------|
| .NET    | `mcr.microsoft.com/dotnet/aspnet`            | `dotnet-sdk` (multi-stage)        |
| Elixir  | `erlang` (OTP)                               | `elixir` + Mix                    |
| Foundry | `mcr.microsoft.com/dotnet/aspnet` (noble/10) | .NET SDK 10 via dotnet-install.sh |
| Python  | `python:slim`                                | Full CPython + pip                |
| Rust    | `debian:bookworm-slim`                       | `rustup` + `cargo`                |

## devcontainer.json rules

- References the project `Dockerfile` as build source
- Feature versions pinned — no `latest` tags anywhere
- Where a feature would re-install something already in the Dockerfile,
  configure the feature to skip that step
- Extensions installed via `customizations.vscode.extensions`

Per-stack features and extensions:
| Stack   | Features                                                | Extensions                                                                     |
|---------|--------------------------------------------------------|--------------------------------------------------------------------------------|
| .NET    | `ghcr.io/devcontainers/features/dotnet`                | `ms-dotnettools.csdevkit`, `jmrog.vscode-nuget-package-manager`                |
| Elixir  | `ghcr.io/devcontainers-contrib/features/elixir`        | `jakebecker.elixir-ls`                                                         |
| Foundry | `ghcr.io/devcontainers/features/azure-cli:1.2.9`       | `ms-dotnettools.csdevkit`, `jmrog.vscode-nuget-package-manager`                |
| Python  | `ghcr.io/devcontainers/features/python`                | `ms-python.vscode-pylance`, `charliermarsh.ruff`, `ms-python.black-formatter`  |
| Rust    | `ghcr.io/devcontainers/features/rust`                  | `rust-lang.rust-analyzer`                                                      |

## Makefile targets (every template)

| Target   | Action                                          |
| -------- | ----------------------------------------------- |
| `help`   | Print available targets **(default)**           |
| `build`  | Build the Docker image                          |
| `run`    | Run the container                               |
| `test`   | Execute the test suite                          |
| `lint`   | Run the linter (no-op outside Dev Container)    |
| `format` | Run the formatter (no-op outside Dev Container) |
| `clean`  | Remove build artefacts                          |

## Quality standards

- No unnecessary packages — every included tool has a documented reason
- Consistent naming conventions, label schemas, and formatting across all five templates
- `LABEL` metadata on every Dockerfile: `maintainer`, `stack`, `layer`
- Works out of the box with "Dev Containers: Reopen in Container"

## Out of scope

CI/CD, application code, Kubernetes/Compose orchestration, registry push workflows.

## Implementation order

1. Python (simplest layer story)
2. Rust (leaner runtime, good contrast)
3. .NET (multi-stage build variation)
4. Elixir (most nuanced BEAM/Mix distinction)
5. Foundry (Azure AI Foundry specialisation of .NET)

Top-level files (`Makefile`, `README.md`, `.devcontainer/`) are written last,
once all five templates are complete.

## Cross-session decisions

See [CONVENTIONS.md](../docs/CONVENTIONS.md) for conventions locked in during previous
sessions. **Read it before generating any file.**

## File generation order within a session

Always generate in this order, reviewing each before proceeding to the next:

1. `Dockerfile`
2. `devcontainer.json`
3. `Makefile`
4. `README.md`

## Cross-file consistency checks (run before ending any session)

- No dev tool appears in both the Dockerfile and devcontainer.json
- Every `make` target is documented in the README
- Every extension in devcontainer.json has a justification in the README
- `LABEL` metadata is present and consistent
- No `latest` tags anywhere in either file
- Feature versions are pinned to exact semver
