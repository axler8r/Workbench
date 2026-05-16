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

| Stage      | Contents                                                                                                                  | Ships to production? |
| ---------- | ------------------------------------------------------------------------------------------------------------------------- | -------------------- |
| `base`     | Pinned `debian:bookworm-20250630-slim`. Locale and env only.                                                              | Yes                  |
| `runtime`  | `ca-certificates`, `libssl3`, `tini`. Runtime ABI surface only.                                                           | Yes                  |
| `deps`     | `build-essential`, `pkg-config`, `make`, `locales`. `vscode` user (uid/gid 1000, default shell `bash`).                   | Yes                  |
| `compiler` | `curl` (build-time fetch only) + `rustup` + `cargo` 1.83.0 (minimal profile). System-wide at `/usr/local/{rustup,cargo}`. | No                   |

The developer shell (`zsh` + oh-my-zsh), `git`, and `sudo` are added on top
of the image by the `common-utils` feature in `devcontainer.json` — they are
not part of the production-target `deps` stage. `curl` lives in the
`compiler` stage because it is only needed to fetch the rustup installer.

The default `docker build` produces the `compiler` stage (full dev environment).
For a production-ready runtime image without the Rust toolchain, see
[Production image](#production-image).

### `devcontainer.json`

References the `Dockerfile` as its build source. The
`ghcr.io/devcontainers/features/common-utils:2.5.8` feature supplies the
developer shell (`zsh` + oh-my-zsh), `git`, and `sudo`, and configures zsh
as the default shell for the existing `vscode` user. `upgradePackages: false`
prevents the feature from running `apt-get upgrade` on every rebuild, which
would undermine the deterministic package set pinned by the Dockerfile.

The `postCreateCommand` adds the Rust development components — clippy,
rustfmt, and rust-analyzer — using `rustup component add` after the
container starts. The official Rust feature is **not** used: rustup is
already installed by the `compiler` stage, so adding it would duplicate
work.

The `rust-analyzer.check.command` setting is wired to `clippy` so the
extension surfaces clippy diagnostics inline rather than just `cargo check`
output.

### `Makefile`

Two overridable variables:

| Variable     | Default          | Purpose                              |
| ------------ | ---------------- | ------------------------------------ |
| `IMAGE_NAME` | `workbench-rust` | Docker image tag used by all targets |
| `WORKSPACE`  | `$(CURDIR)`      | Host path mounted into the container |

The default target is `help`.

### `README.md`

This file.

## Make targets

| Target   | Description                                   |
| -------- | --------------------------------------------- |
| `help`   | Print available targets                       |
| `build`  | Build the Dev Container image                 |
| `run`    | Run the container with the workspace mounted  |
| `test`   | Run cargo test inside the container           |
| `lint`   | Run clippy (no-op outside the Dev Container)  |
| `format` | Run rustfmt (no-op outside the Dev Container) |
| `clean`  | Remove build artefacts                        |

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
