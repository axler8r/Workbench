# Dev Container Templates

Production-quality VS Code Dev Container skeletons for five language stacks.
Each template is self-contained and ready to use with "Dev Containers: Reopen
in Container" — or independently via Docker and `make`.

## Templates

| Stack   | Directory             | Base image                                      | Compiler layer                       |
| ------- | --------------------- | ----------------------------------------------- | ------------------------------------ |
| .NET    | `templates/dotnet`    | `mcr.microsoft.com/dotnet/aspnet:9.0-...`       | .NET SDK 9 via dotnet-install        |
| Elixir  | `templates/elixir`    | `erlang:27.3-slim`                              | Elixir 1.17.3 + Mix                  |
| Foundry | `templates/foundry`   | `mcr.microsoft.com/dotnet/aspnet:10.0.8-noble`  | .NET SDK 10.0.300 via dotnet-install |
| Python  | `templates/python`    | `python:3.13-slim-bookworm`                     | pip + build tools                    |
| Rust    | `templates/rust`      | `debian:bookworm-20250630-slim`                 | rustup + cargo 1.83.0                |

Each template contains exactly four files:

```
templates/<stack>/
  Dockerfile        # Four-stage build: base → runtime → deps → compiler
  devcontainer.json # VS Code Dev Container configuration
  Makefile          # Seven-target interface (help build run test lint format clean)
  README.md         # Prerequisites, quick start, per-file rationale
```

## Usage

Copy the template for your stack into a project directory. Files are placed as
follows:

| File                | Destination      |
| ------------------- | ---------------- |
| `Dockerfile`        | `.devcontainer/` |
| `devcontainer.json` | `.devcontainer/` |
| `README.md`         | `.devcontainer/` |
| `Makefile`          | project root     |

Replace `rust` with `dotnet`, `elixir`, `foundry`, or `python` as needed.

### install.sh (Linux / macOS)

```sh
curl -fsSL https://raw.githubusercontent.com/axler8r/Workbench/stable/install.sh | \
  bash -s -- --stack rust
```

### install.ps1 (Windows PowerShell)

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://raw.githubusercontent.com/axler8r/Workbench/stable/install.ps1'))) -Stack rust
```

`Invoke-RestMethod` downloads the script as a string; wrapping it in
`[scriptblock]::Create()` and invoking with `&` passes the `-Stack` parameter
without saving a file to disk, so execution policy is not a factor.

### curl (manual)

Downloads the repo as a tarball and extracts only the template you want:

```sh
cd /path/to/my-project
mkdir -p .devcontainer
curl -L "https://github.com/axler8r/Workbench/archive/refs/heads/stable.tar.gz" | \
  tar -xz --strip-components=3 -C .devcontainer/ '*/templates/rust/'
mv .devcontainer/Makefile .
```

### gh

Identical to the `curl` method but uses your existing GitHub CLI credentials —
useful for private repos:

```sh
cd /path/to/my-project
mkdir -p .devcontainer
gh api repos/axler8r/Workbench/tarball/stable | \
  tar -xz --strip-components=3 -C .devcontainer/ '*/templates/rust/'
mv .devcontainer/Makefile .
```

`gh` also supports bootstrapping a brand-new GitHub-hosted project if this repo
is marked as a [template repository][gh-template]:

```sh
gh repo create my-project --template axler8r/Workbench --clone
```

[gh-template]: https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-template-repository

### Clone and copy

```sh
git clone --depth=1 https://github.com/axler8r/Workbench.git /tmp/workbench
cd /path/to/my-project
mkdir -p .devcontainer
cp /tmp/workbench/templates/rust/Dockerfile \
   /tmp/workbench/templates/rust/devcontainer.json \
   /tmp/workbench/templates/rust/README.md \
   .devcontainer/
cp /tmp/workbench/templates/rust/Makefile .
rm -rf /tmp/workbench
```

### Open in VS Code

```sh
code /path/to/my-project
# F1 → "Dev Containers: Reopen in Container"
```

Or drive it from the host with `make`:

```sh
cd /path/to/my-project
make help     # print all available targets
make build    # build the Dev Container image
make run      # drop into a shell inside the container
make test     # run the test suite inside the container
```

## Make targets (all templates)

| Target   | Description                                         |
| -------- | --------------------------------------------------- |
| `help`   | Print available targets **(default)**               |
| `build`  | Build the Dev Container image                       |
| `run`    | Run the container with the workspace mounted        |
| `test`   | Execute the test suite inside the container         |
| `lint`   | Run the linter (no-op outside the Dev Container)    |
| `format` | Run the formatter (no-op outside the Dev Container) |
| `clean`  | Remove build artefacts                              |

## Design principles

- **Four-layer Dockerfile** — `base → runtime → deps → compiler`. The first
  three layers ship to production; the compiler layer is development-only.
  Target an earlier stage with `docker build --target deps` for a slim runtime
  image without the language toolchain.
- **No dev tooling in the Dockerfile** — linters, formatters, and language
  servers go in `devcontainer.json` or are added via `postCreateCommand`.
  The Dockerfile installs only what is needed to build and run code.
- **Reproducible builds** — all image references and toolchain versions are
  pinned to explicit versions; no `latest` tags anywhere.
- **Consistent interface** — every template exposes the same seven `make`
  targets with the same semantics, regardless of stack.

## Conventions

Cross-session implementation decisions — exact image tags, pinned versions,
Makefile variable names, README structure — are recorded in
[CONVENTIONS.md](docs/CONVENTIONS.md).
