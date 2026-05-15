# Rust Dev Container

A production-quality VS Code Dev Container skeleton for Rust projects. The
container provides a minimal, reproducible Rust development environment with
clippy, rustfmt, and rust-analyzer available inside VS Code — and nothing
extra in the production-facing image layers.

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

| Stage      | Contents                                                          | Ships to production? |
|------------|-------------------------------------------------------------------|----------------------|
| `base`     | Pinned `debian:bookworm-20250630-slim`. Locale and env only.     | Yes                  |
| `runtime`  | `ca-certificates`, `libssl3`, `tini`. Runtime ABI surface only.  | Yes                  |
| `deps`     | `zsh`, `make`, `git`, `curl`, `build-essential`, `pkg-config`, `sudo`. `vscode` user (uid/gid 1000). | Yes |
| `compiler` | `rustup` + `cargo` 1.83.0 (minimal profile). System-wide at `/usr/local/{rustup,cargo}`. | No |

The default `docker build` produces the `compiler` stage (full dev environment).
For a production-ready runtime image without the Rust toolchain, see
[Production image](#production-image).

### `devcontainer.json`

References the `Dockerfile` as its build source. The `postCreateCommand`
adds the development components — clippy, rustfmt, and rust-analyzer — using
`rustup component add` after the container starts. No `features` block is
used: rustup is already installed by the `compiler` stage, so adding the
official Rust feature would duplicate work.

The `rust-analyzer.check.command` setting is wired to `clippy` so the
extension surfaces clippy diagnostics inline rather than just `cargo check`
output.

### `Makefile`

Two overridable variables:

| Variable     | Default          | Purpose                              |
|--------------|------------------|--------------------------------------|
| `IMAGE_NAME` | `workbench-rust` | Docker image tag used by all targets |
| `WORKSPACE`  | `$(CURDIR)`      | Host path mounted into the container |

The default target is `help`.

### `README.md`

This file.

## Make targets

| Target   | Description                                        |
|----------|----------------------------------------------------|
| `help`   | Print available targets                            |
| `build`  | Build the Dev Container image                      |
| `run`    | Run the container with the workspace mounted       |
| `test`   | Run cargo test inside the container                |
| `lint`   | Run clippy (no-op outside the Dev Container)       |
| `format` | Run rustfmt (no-op outside the Dev Container)      |
| `clean`  | Remove build artefacts                             |

`lint` and `format` detect whether they are running inside a container by
checking `$REMOTE_CONTAINERS`, `$CODESPACES`, and `/.dockerenv`. Outside a
container they print a skip message and exit cleanly.

## VS Code extensions

### `rust-lang.rust-analyzer`

The official Rust language server maintained by the rust-lang organisation.
Provides code completion, hover documentation, inline diagnostics, go-to
definition, and refactoring support. It is the only LSP-capable extension for
Rust and has no feature-equivalent alternative.

## Production image

To build a slim runtime image without the Rust toolchain — suitable for
copying pre-compiled binaries into — target the `deps` stage:

```sh
docker build --target deps -t myapp-runtime .
```

The `deps` stage retains `build-essential` and `pkg-config` so that
native crates can be compiled against system libraries if needed.

## Conventions

Project-wide template conventions are captured in
[DECISIONS.md](../../.claude/DECISIONS.md) in the `.claude/` directory.
