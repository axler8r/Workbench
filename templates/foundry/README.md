# Foundry Dev Container

A production-quality VS Code Dev Container skeleton for building .NET agents
on [Azure AI Foundry](https://ai.azure.com). The container provides the .NET
SDK, Azure CLI, and C# Dev Kit inside VS Code — and nothing extra in the
production-facing image layers.

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) 24+
- [VS Code](https://code.visualstudio.com/) with the
  [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
  extension
- `make`
- An Azure subscription with an AI Foundry project (for `az login`)

## Quick start

```sh
# Open in VS Code and reopen in container
code .
# Then: F1 → "Dev Containers: Reopen in Container"
```

Once inside the container, authenticate with Azure:

```sh
az login
```

Or use Docker directly:

```sh
make build
make run
```

## Files

### `Dockerfile`

Four-stage multi-stage build. Each stage is independently targetable:

| Stage      | Contents                                                                                                         | Ships to production? |
| ---------- | ---------------------------------------------------------------------------------------------------------------- | -------------------- |
| `base`     | Pinned `mcr.microsoft.com/dotnet/aspnet:10.0.8-noble`. Locale and env only.                                      | Yes                  |
| `runtime`  | `ca-certificates`, `tini`. The ASP.NET runtime is inherited from the base image.                                 | Yes                  |
| `deps`     | `build-essential`, `pkg-config`, `make`, `locales`. `vscode` user (uid/gid 1000, default shell `bash`).          | Yes                  |
| `compiler` | `curl` (build-time fetch only) + .NET SDK 10.0.300 installed via `dotnet-install.sh` to `/usr/local/dotnet-sdk`. | No                   |

The developer shell (`zsh` + oh-my-zsh), `git`, and `sudo` are added on top
of the image by the `common-utils` feature in `devcontainer.json` — they are
not part of the production-target `deps` stage. `curl` lives in the
`compiler` stage because it is only needed to fetch `dotnet-install.sh`.

The base image (`mcr.microsoft.com/dotnet/aspnet`) ships the ASP.NET runtime —
enough to execute a published .NET application — but does NOT include
`dotnet build`, `dotnet publish`, or `dotnet new`. Those commands come from the
SDK in the `compiler` stage.

The default `docker build` produces the `compiler` stage (full dev environment).
For slim production images, see [Production image](#production-image).

### `devcontainer.json`

References the `Dockerfile` as its build source. Two features are layered on
top of the built image:

- `ghcr.io/devcontainers/features/common-utils:2.5.8` supplies the developer
  shell (`zsh` + oh-my-zsh), `git`, and `sudo`, and configures zsh as the
  default shell for the existing `vscode` user. `upgradePackages: false`
  prevents the feature from running `apt-get upgrade` on every rebuild,
  which would undermine the deterministic package set pinned by the
  Dockerfile.
- `ghcr.io/devcontainers/features/azure-cli:1.2.9` installs the Azure CLI.
  This is the correct place for a dev-only CLI tool: it does not belong in
  any production-facing Dockerfile stage.

The .NET SDK is already installed by the `compiler` stage, so the dotnet
devcontainer feature is not used.

The `dotnet.dotnetPath` setting points VS Code to the SDK at
`/usr/local/dotnet-sdk/dotnet` so that C# Dev Kit resolves the non-standard
install location correctly.

### `Makefile`

Two overridable variables:

| Variable     | Default             | Purpose                              |
| ------------ | ------------------- | ------------------------------------ |
| `IMAGE_NAME` | `workbench-foundry` | Docker image tag used by all targets |
| `WORKSPACE`  | `$(CURDIR)`         | Host path mounted into the container |

The default target is `help`.

### `README.md`

This file.

## Make targets

| Target   | Description                                                             |
| -------- | ----------------------------------------------------------------------- |
| `help`   | Print available targets                                                 |
| `build`  | Build the Dev Container image                                           |
| `run`    | Run the container with the workspace mounted                            |
| `test`   | Run dotnet test inside the container                                    |
| `lint`   | Run dotnet format --verify-no-changes (no-op outside the Dev Container) |
| `format` | Run dotnet format (no-op outside the Dev Container)                     |
| `clean`  | Remove build artefacts                                                  |

`lint` and `format` detect whether they are running inside a container by
checking `$REMOTE_CONTAINERS`, `$CODESPACES`, and `/.dockerenv`. Outside a
container they print a skip message and exit cleanly.

## VS Code extensions

### `ms-dotnettools.csdevkit`

C# Dev Kit from Microsoft. Provides IntelliSense, project system integration,
test explorer, debugging, and solution/project management for .NET projects.
It supersedes the standalone C# extension and is the authoritative tooling for
C# development in VS Code. There is no feature-equivalent alternative.

### `jmrog.vscode-nuget-package-manager`

NuGet Package Manager UI for VS Code. Allows browsing, installing, updating,
and removing NuGet packages directly from the editor without leaving VS Code or
running `dotnet add package` manually. Essential for managing the Azure AI
Foundry SDK packages (e.g. `Azure.AI.Projects`, `Azure.Identity`) and their
version constraints.

## Production image

The foundry stack uses the multi-stage build pattern to separate SDK from
runtime. The `base` image already contains the ASP.NET runtime, but the SDK
(needed to build and publish) is only in the `compiler` stage.

**Development image (full SDK):**

```sh
docker build -t myapp-dev .
```

**Build and publish inside the compiler stage:**

```sh
docker build --target compiler -t myapp-builder .
docker run --rm -v $(pwd):/workspaces/foundry myapp-builder \
    dotnet publish /workspaces/foundry -c Release -o /tmp/publish
```

**Slim runtime image (no SDK):**

Target the `deps` stage to get the ASP.NET runtime plus the developer shell,
without the .NET SDK:

```sh
docker build --target deps -t myapp-runtime .
```

The `deps` stage retains `build-essential` and `pkg-config` so that native
interop libraries can be compiled against system libraries if needed.

For the leanest possible production image, target `runtime`:

```sh
docker build --target runtime -t myapp-slim .
```

This gives you the ASP.NET runtime, `ca-certificates`, and `tini` — nothing
else. Copy published output from a `compiler`-stage build into this image in
your own multi-stage production `Dockerfile`.

## Conventions

Project-wide template conventions are captured in
[DECISIONS.md](../../.claude/DECISIONS.md) in the `.claude/` directory.
