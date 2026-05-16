# Elixir Dev Container

A production-quality VS Code Dev Container skeleton for Elixir projects. The
container provides a minimal, reproducible Elixir development environment with
ElixirLS available inside VS Code — and nothing extra in the production-facing
image layers.

The design reflects the fundamental BEAM architecture: **Erlang/OTP is the
runtime**; **Elixir + Mix is the compiler layer** that is not needed once an
application is compiled into a release.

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

| Stage      | Contents                                                                                                                 | Ships to production? |
| ---------- | ------------------------------------------------------------------------------------------------------------------------ | -------------------- |
| `base`     | `erlang:27.3-slim` (BEAM VM + OTP). Locale and env only.                                                                 | Yes                  |
| `runtime`  | `ca-certificates`, `libssl3`, `tini`. Runtime ABI surface only.                                                          | Yes                  |
| `deps`     | `build-essential`, `pkg-config`, `make`, `locales`, `unzip`. `vscode` user (uid/gid 1000, default shell `bash`).         | Yes                  |
| `compiler` | `curl` (build-time fetch only) + Elixir 1.17.3 (prebuilt OTP-27 release). Mix + Hex. System-wide at `/usr/local/elixir`. | No                   |

The developer shell (`zsh` + oh-my-zsh), `git`, and `sudo` are added on top
of the image by the `common-utils` feature in `devcontainer.json` — they are
not part of the production-target `deps` stage. `curl` lives in the
`compiler` stage because it is only needed to fetch the Elixir release.
`unzip` is retained in `deps` because it is also a small, build-time-only
tool but is grouped with the rest of the apt-installed dev tooling.

**Why `erlang` is the base image.** A compiled Elixir application — built with
`mix release` — is a self-contained Erlang release. It runs directly on the
BEAM virtual machine (OTP) with no Elixir toolchain present. The `erlang:27-slim`
image provides exactly this: OTP standard libraries and the BEAM VM, and nothing
else. Elixir itself only needs to be present during development and compilation.

**Why Elixir + Mix is the compiler layer.** Elixir and Mix are needed to write,
compile, and test code. They are not needed to run a compiled release in
production. Placing them in the `compiler` stage keeps the production-targeted
`runtime` and `deps` stages free of development tooling.

The default `docker build` produces the `compiler` stage (full dev environment).
For a production-ready runtime image without Elixir, see
[Production image](#production-image).

### `devcontainer.json`

References the `Dockerfile` as its build source. The
`ghcr.io/devcontainers/features/common-utils:2.5.8` feature supplies the
developer shell (`zsh` + oh-my-zsh), `git`, and `sudo`, and configures zsh
as the default shell for the existing `vscode` user. `upgradePackages: false`
prevents the feature from running `apt-get upgrade` on every rebuild, which
would undermine the deterministic package set pinned by the Dockerfile. The
`terminal.integrated.defaultProfile.linux` setting in `customizations.vscode`
matches that default.

An Elixir devcontainer feature is **not** used: Elixir and Mix are already
installed by the `compiler` stage, so adding it would duplicate work and
risk version conflicts.

### `Makefile`

Two overridable variables:

| Variable     | Default            | Purpose                              |
| ------------ | ------------------ | ------------------------------------ |
| `IMAGE_NAME` | `workbench-elixir` | Docker image tag used by all targets |
| `WORKSPACE`  | `$(CURDIR)`        | Host path mounted into the container |

The default target is `help`.

### `README.md`

This file.

## Make targets

| Target   | Description                                      |
| -------- | ------------------------------------------------ |
| `help`   | Print available targets                          |
| `build`  | Build the Dev Container image                    |
| `run`    | Run the container with the workspace mounted     |
| `test`   | Run mix test inside the container                |
| `lint`   | Run mix credo (no-op outside the Dev Container)  |
| `format` | Run mix format (no-op outside the Dev Container) |
| `clean`  | Remove build artefacts                           |

`lint` and `format` detect whether they are running inside a container by
checking `$REMOTE_CONTAINERS`, `$CODESPACES`, and `/.dockerenv`. Outside a
container they print a skip message and exit cleanly.

## VS Code extensions

### `jakebecker.elixir-ls`

ElixirLS is the language server for Elixir, maintained by Jake Becker and the
ElixirLS contributors. It provides code completion, inline diagnostics,
go-to definition, hover documentation, and an integrated debugger for Elixir
projects. It is the only actively maintained Elixir LSP implementation for
VS Code and has no feature-equivalent alternative.

## Production image

An Elixir application compiled with `mix release` produces a self-contained
Erlang release that only requires the Erlang runtime — not Elixir — to run.
To build a slim runtime image without the Elixir toolchain, target the
`runtime` stage:

```sh
docker build --target runtime -t myapp-runtime .
```

The `runtime` stage retains `ca-certificates`, `libssl3`, and `tini`, which
are sufficient to run an OTP release.

If native compilation of NIFs (Native Implemented Functions) is required
at image-build time, target the `deps` stage instead:

```sh
docker build --target deps -t myapp-deps .
```

The `deps` stage retains `build-essential` and `pkg-config` so that native
extensions can be compiled against system libraries.

## Conventions

Project-wide template conventions are captured in
[DECISIONS.md](../../.claude/DECISIONS.md) in the `.claude/` directory.
