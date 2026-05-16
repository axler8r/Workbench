# Python Dev Container

A production-quality VS Code Dev Container skeleton for Python projects. The
container provides a minimal, reproducible Python development environment with
Pylance, Ruff, and Black available inside VS Code — and nothing extra in the
production-facing image layers.

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) 24+
- [VS Code](https://code.visualstudio.com/) with the
  [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
  extension
- `make`

## Quick start

```sh
# Open in VS Code and reopen in container
code .
# Then: F1 → "Dev Containers: Reopen in Container"
```

Or use Docker directly:

```sh
make build
make run
```

## Files

### `Dockerfile`

Four-stage multi-stage build. Each stage is independently targetable:

| Stage      | Contents                                                                                                | Ships to production? |
| ---------- | ------------------------------------------------------------------------------------------------------- | -------------------- |
| `base`     | Pinned `python:3.13-slim-bookworm`. Locale and env only.                                                | Yes                  |
| `runtime`  | `ca-certificates`, `libssl3`, `tini`. Runtime ABI surface only.                                         | Yes                  |
| `deps`     | `build-essential`, `pkg-config`, `make`, `locales`. `vscode` user (uid/gid 1000, default shell `bash`). | Yes                  |
| `compiler` | Upgraded `pip` + `build`, `wheel`, `setuptools`. Python is inherited from the base image.               | No                   |

The developer shell (`zsh` + oh-my-zsh), `git`, and `sudo` are added on top
of the image by the `common-utils` feature in `devcontainer.json` — they are
not part of the production-target `deps` stage.

The default `docker build` produces the `compiler` stage (full dev environment).
For a production-ready runtime image without the build tools, see
[Production image](#production-image).

### `devcontainer.json`

References the `Dockerfile` as its build source. The
`ghcr.io/devcontainers/features/common-utils:2.5.8` feature supplies the
developer shell (`zsh` + oh-my-zsh), `git`, and `sudo`, and configures zsh
as the default shell for the existing `vscode` user. `upgradePackages: false`
prevents the feature from running `apt-get upgrade` on every rebuild, which
would undermine the deterministic package set pinned by the Dockerfile.

A Python feature is **not** used: Python is already installed by the
`python:3.13-slim-bookworm` base image, so adding it would duplicate work
and risk version conflicts.

The `python.defaultInterpreterPath` setting is pinned to `/usr/local/bin/python3`
so VS Code picks up the system Python immediately. The `[python]` language-scoped
formatter setting wires Black as the default formatter for Python files.

### `Makefile`

Two overridable variables:

| Variable     | Default            | Purpose                              |
| ------------ | ------------------ | ------------------------------------ |
| `IMAGE_NAME` | `workbench-python` | Docker image tag used by all targets |
| `WORKSPACE`  | `$(CURDIR)`        | Host path mounted into the container |

The default target is `help`.

### `README.md`

This file.

## Make targets

| Target   | Description                                  |
| -------- | -------------------------------------------- |
| `help`   | Print available targets                      |
| `build`  | Build the Dev Container image                |
| `run`    | Run the container with the workspace mounted |
| `test`   | Run pytest inside the container              |
| `lint`   | Run ruff (no-op outside the Dev Container)   |
| `format` | Run black (no-op outside the Dev Container)  |
| `clean`  | Remove build artefacts                       |

`lint` and `format` detect whether they are running inside a container by
checking `$REMOTE_CONTAINERS`, `$CODESPACES`, and `/.dockerenv`. Outside a
container they print a skip message and exit cleanly.

## VS Code extensions

### `ms-python.vscode-pylance`

The official Python language server from Microsoft. Pylance provides rich type
checking (via Pyright), intelligent completions, import organisation, and
go-to-definition. It is the only LSP-capable extension for Python in VS Code
and has no feature-equivalent alternative.

### `charliermarsh.ruff`

Ruff is an extremely fast Python linter written in Rust. A single tool replaces
flake8, isort, pyupgrade, pep8-naming, and many other plugins, running
ten to one hundred times faster than the tools it supersedes. The VS Code
extension surfaces diagnostics inline and can apply fixes on save.

### `ms-python.black-formatter`

The official Black formatter extension from Microsoft. Black enforces a
deterministic, opinionated code style with no configuration required. It is
wired as the default formatter for Python files via the
`[python].editor.defaultFormatter` setting in `devcontainer.json`.

## Production image

To build a slim runtime image without the Python build tools — suitable for
running a Python application — target the `deps` stage:

```sh
docker build --target deps -t myapp-runtime .
```

The `deps` stage retains `build-essential` and `pkg-config` so that packages
with C extension modules can be compiled if needed. Python itself is inherited
from the `python:3.13-slim-bookworm` base image and is present in all stages.

## Conventions

Project-wide template conventions are captured in
[DECISIONS.md](../../.claude/DECISIONS.md) in the `.claude/` directory.
