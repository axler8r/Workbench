# .NET Dev Container

A production-quality VS Code Dev Container skeleton for .NET projects. The
container provides a minimal, reproducible .NET development environment with
the .NET SDK, `dotnet format`, and C# Dev Kit available inside VS Code — and
nothing extra in the production-facing image layers.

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

| Stage      | Contents                                                                                       | Ships to production? |
|------------|------------------------------------------------------------------------------------------------|----------------------|
| `base`     | Pinned `mcr.microsoft.com/dotnet/aspnet:9.0-bookworm-slim`. Locale and env only.             | Yes                  |
| `runtime`  | `ca-certificates`, `tini`. The ASP.NET runtime (dotnet runtime + ASP.NET libs) is inherited from the base image. | Yes |
| `deps`     | `zsh`, `make`, `git`, `curl`, `build-essential`, `pkg-config`, `sudo`. `vscode` user (uid/gid 1000). | Yes |
| `compiler` | .NET SDK 9.0.105 installed via `dotnet-install.sh` to `/usr/local/dotnet-sdk`. | No |

The `base` image (`mcr.microsoft.com/dotnet/aspnet`) ships the ASP.NET
runtime — enough to execute a published .NET application — but does NOT
include `dotnet build`, `dotnet publish`, or `dotnet new`. Those commands
come from the SDK in the `compiler` stage.

The default `docker build` produces the `compiler` stage (full dev
environment). For slim production images, see
[Production image](#production-image).

### `devcontainer.json`

References the `Dockerfile` as its build source. No `features` block is
used: the .NET SDK is already installed by the `compiler` stage, so adding
the official dotnet feature would duplicate work. `dotnet format` (built
into the SDK) provides formatting and linting without any additional tool
installation.

The `dotnet.dotnetPath` setting points VS Code to the SDK location at
`/usr/local/dotnet-sdk/dotnet` so that C# Dev Kit resolves the toolchain
correctly.

### `Makefile`

Two overridable variables:

| Variable     | Default            | Purpose                              |
|--------------|--------------------|--------------------------------------|
| `IMAGE_NAME` | `workbench-dotnet` | Docker image tag used by all targets |
| `WORKSPACE`  | `$(CURDIR)`        | Host path mounted into the container |

The default target is `help`.

### `README.md`

This file.

## Make targets

| Target   | Description                                                  |
|----------|--------------------------------------------------------------|
| `help`   | Print available targets                                      |
| `build`  | Build the Dev Container image                                |
| `run`    | Run the container with the workspace mounted                 |
| `test`   | Run dotnet test inside the container                         |
| `lint`   | Run dotnet format --verify-no-changes (no-op outside the Dev Container) |
| `format` | Run dotnet format (no-op outside the Dev Container)          |
| `clean`  | Remove build artefacts                                       |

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
and removing NuGet packages directly from the editor without leaving VS Code
or running `dotnet add package` commands manually. Particularly useful for
exploring package versions and transitive dependencies.

## Production image

The .NET stack uses the multi-stage build pattern to separate SDK from
runtime. The `base` image already contains the ASP.NET runtime, but the SDK
(needed to build and publish) is only in the `compiler` stage.

**Development image (full SDK):**

```sh
docker build -t myapp-dev .
```

**Build and publish inside the compiler stage:**

```sh
# Build using the compiler stage as builder
docker build --target compiler -t myapp-builder .
docker run --rm -v $(pwd):/workspaces/dotnet myapp-builder \
    dotnet publish /workspaces/dotnet -c Release -o /tmp/publish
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
