# Template Decisions

Cross-session conventions locked in during implementation.
Update this file at the end of every session and commit it.
CLAUDE.md references it so it is loaded automatically next session.

## Status

| Stack   | Status   | Session notes                                                   |
| ------- | -------- | --------------------------------------------------------------- |
| Python  | Complete | Language-runtime base; pip build tools in compiler stage        |
| Rust    | Complete | First stack — established all baseline conventions              |
| .NET    | Complete | aspnet base image; SDK via dotnet-install.sh script             |
| Elixir  | Complete | BEAM/OTP base; Elixir installed from GitHub zip                 |
| Foundry | Complete | .NET 10 specialisation; azure-cli feature; no postCreateCommand |

## Locked Conventions

### Dockerfile vs. devcontainer.json feature — decision rule

> **A tool belongs in the Dockerfile only if it must be present in the
> production image** (i.e. when the build target is the `deps` stage and no
> dev-container features are applied). **Otherwise, it belongs as a feature in
> `devcontainer.json`.**

Three corollaries:

1. **Build-time-only tooling invoked by a later Dockerfile stage** stays in
   the Dockerfile. Features run _after_ the Dockerfile build completes, so
   they cannot supply tools that earlier stages need. Place such tools in the
   stage that actually uses them — e.g. `curl` is needed by `compiler` to
   fetch language toolchains, so it lives in `compiler`, not `deps`. This
   keeps the production-target image lean.
2. **Production-required runtime libraries** stay in the Dockerfile (in the
   appropriate `runtime` or `deps` stage).
3. **Pure developer ergonomics** — shells, prompts, language servers,
   linters, debuggers, sudo for interactive convenience — go in features.

#### Quick lookup

| Tool / artefact                          | Where                          | Why                                                                                                            |
| ---------------------------------------- | ------------------------------ | -------------------------------------------------------------------------------------------------------------- |
| `build-essential`                        | `deps`                         | Compile-time toolchain; downstream consumers may compile native code against `--target deps`                   |
| `pkg-config`                             | `deps`                         | Same                                                                                                           |
| `locales` + `locale-gen`                 | `deps`                         | UTF-8 locale must exist in production runtime                                                                  |
| `make`                                   | implicit via `build-essential` | `build-essential` pulls in `make` as a transitive dep; no explicit entry needed                                |
| `unzip` (elixir only)                    | `deps`                         | Used by `compiler` to extract the Elixir release; tiny, retained in deps for symmetry with other tooling       |
| `curl`                                   | `compiler`                     | Build-time only — fetches `dotnet-install.sh`, the rustup installer, and the Elixir release. Keeps `deps` lean |
| `vscode` user (uid/gid 1000)             | `deps`                         | Production should run as non-root; common-utils detects the existing user and just flips the default shell     |
| `git`                                    | feature (`common-utils`)       | Pure dev tool; no Dockerfile stage uses it                                                                     |
| `sudo`                                   | feature (`common-utils`)       | Dev-only privilege escalation                                                                                  |
| `zsh` + oh-my-zsh + default-shell change | feature (`common-utils`)       | Pure shell ergonomics                                                                                          |
| Linters, formatters, LSPs                | feature or extension           | Already the project's rule                                                                                     |

The single feature `ghcr.io/devcontainers/features/common-utils:2.5.8`
provides git, sudo, zsh, oh-my-zsh, and configures zsh as the default shell.
No standalone `git` feature is needed — common-utils installs git already.

### Dockerfile

- **Base images** — Debian-family stacks: pinned to date-suffixed slim tag
  (e.g. `debian:bookworm-20250630-slim`). Language-runtime stacks: pinned to
  explicit minor version (e.g. `python:3.13-slim-bookworm`). No `latest`, no
  digest pinning.
- **System packages (apt/apk)** — NOT pinned individually. Determinism comes
  from the date-suffixed base image tag. Per-package pinning is brittle across
  Debian point-release rolls.
- **Stage names** — exactly `base`, `runtime`, `deps`, `compiler` in every
  stack's Dockerfile. Same names, same order, no variation.
- **LABEL schema** — `maintainer`, `stack`, `layer` on every stage. Layer
  values lowercase: `base | runtime | deps | compiler`. Example:
  ```
  LABEL maintainer="github.com/AxlER8R" \
        stack="rust" \
        layer="deps"
  ```
- **Stage contents**
  - `base` — OS image + `ENV` only. No packages.
  - `runtime` — Strictly what is needed to RUN a compiled binary (e.g.
    `ca-certificates`, `libssl3`, `tini`). Nothing else.
  - `deps` — Compile-time toolchain (`build-essential`, `pkg-config`)
    - runtime requirements (`locales`). `vscode` user created here. **No
      developer shell tooling** — `git`, `sudo`, `zsh`, `oh-my-zsh` are added
      by the `common-utils` feature in `devcontainer.json`. `make` is available
      transitively via `build-essential`; it is not listed explicitly.
  - `compiler` — Language toolchain (rustup, dotnet-sdk, elixir, etc.) plus
    `curl` to fetch them. Dev-only; production users target `deps`.
- **Compile-time toolchain lives in `deps`** — `build-essential` and
  language-specific compile prerequisites go in `deps`, not `compiler`, so
  that `docker build --target deps` produces an image that can still compile
  native code. Established by the Rust template.
- **`--mount=type=cache`** required on every `apt-get` block:
  - `/var/cache/apt,sharing=locked`
  - `/var/lib/apt,sharing=locked`
  - Precede with `rm -f /etc/apt/apt.conf.d/docker-clean` or the cache mount
    is silently bypassed.
- **`vscode` user** — uid/gid `1000`, default shell `/bin/bash` in the
  Dockerfile, created in the `deps` stage. The `common-utils` feature flips
  the default shell to zsh and installs sudo + oh-my-zsh on top in the dev
  container. Creation snippet:
  ```
  RUN groupadd --gid 1000 vscode && \
      useradd --uid 1000 --gid 1000 -m -s /bin/bash vscode
  ```
- **Toolchain install location** — system-wide (`/usr/local/<tool>`),
  chowned to `vscode:vscode` after install. Ensures the toolchain is
  accessible regardless of which user is active.
- **Toolchain profile** — minimal in the Dockerfile (compiler + std + cargo
  only). Dev components (linter, formatter, LSP) added at container-start
  time via `postCreateCommand`.
- **`WORKDIR`** — `/workspaces/<stack>` (e.g. `/workspaces/rust`). Must
  match `workspaceFolder` in `devcontainer.json`.
- **`ENTRYPOINT`** — `["/usr/bin/tini", "--"]`; **`CMD`** — `["bash"]`
  (zsh is added by the `common-utils` feature in the dev container; bare
  `docker run` against a Dockerfile-only image falls back to bash).
- **`USER`** — switch to `vscode` at the end of the `compiler` stage.
- **Syntax directive** — `# syntax=docker/dockerfile:1.7` as the first line
  (enables `--mount=type=cache` and other BuildKit features).

### devcontainer.json

- **Build source** — always `"build": { "dockerfile": "Dockerfile" }`.
  Never use a pre-built image reference.
- **`common-utils` feature is mandatory** — every template adds
  `ghcr.io/devcontainers/features/common-utils:2.5.8` with options:
  `installZsh: true`, `configureZshAsDefaultShell: true`,
  `installOhMyZsh: true`, `installOhMyZshConfig: true`,
  `username: vscode`, `userUid: "1000"`, `userGid: "1000"`,
  `upgradePackages: false`. This supplies the developer shell (zsh +
  oh-my-zsh), git, sudo, and reuses the `vscode` user the Dockerfile already
  created. `upgradePackages: false` is critical — without it, common-utils
  runs `apt-get upgrade` on every build, undermining the deterministic
  package set the Dockerfile pinned.
- **Other features** — if the Dockerfile already installs a toolchain, do
  not use the matching devcontainer feature (avoids conflicts and double-
  installs). Exception: if a feature provides something the Dockerfile
  genuinely cannot (e.g. a complex VS Code integration), use it and pin to
  exact semver (never `latest`).
- **Dev components via `postCreateCommand`** — clippy, rustfmt, rust-analyzer
  and equivalents are added by `postCreateCommand` after container start, not
  in the Dockerfile.
- **`remoteUser` and `containerUser`** — both `"vscode"`.
- **`workspaceFolder`** — `/workspaces/<stack>`. Must match Dockerfile
  `WORKDIR`.
- **Feature version pins** — exact semver string (e.g. `"1.2.3"`), never
  `"latest"` or a partial version.

### Makefile

- **Variables** — `IMAGE_NAME ?= workbench-<stack>` and
  `WORKSPACE ?= $(CURDIR)` at the top of every template Makefile.
- **Default goal** — `.DEFAULT_GOAL := help` (first line after variables).
- **`help` implementation** — awk over `##`-prefixed comments, verbatim:
  ```makefile
  help: ## Print available targets
  	@awk 'BEGIN{FS=":.*##"} /^[a-zA-Z_-]+:.*##/ {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
  ```
- **`lint`/`format` no-op detection** — three-signal check in every stack:
  ```makefile
  @if [ -z "$$REMOTE_CONTAINERS" ] && [ -z "$$CODESPACES" ] && [ ! -f /.dockerenv ]; then \
      echo "<target>: skipped (run inside the Dev Container)"; \
  else <command>; fi
  ```
- **`.PHONY`** — declare all 7 targets: `help build run test lint format clean`.

### README

- **Section order** — `# <Stack> Dev Container` → `## Prerequisites` →
  `## Quick start` → `## Files` → `## Make targets` → `## VS Code extensions`
  → `## Production image` → `## Conventions`.
- **Subsections** — `###` level under `## Files` and `## VS Code extensions`.
- **Shell fences** — all shell commands in ` ```sh ` blocks.
- **Make targets table** — Markdown table with `Target` and `Description`
  columns; one-liner descriptions match the `##` comments in the Makefile.
- **Extension justification** — each extension under `## VS Code extensions`
  gets a `###` heading and a paragraph explaining what it provides and why
  there is no alternative.
- **Production image section** — every README documents
  `docker build --target deps -t myapp-runtime .` and explains what the
  `deps` stage provides for downstream use.
- **Conventions link** — last section links to `../../docs/CONVENTIONS.md`.

### Python-specific (locked 2026-05-15)

- **Base image** — `python:3.13-slim-bookworm`
- **No `postCreateCommand`** — pip build tools (`pip`, `build`, `wheel`, `setuptools`)
  are installed in the compiler stage. Linters and formatters are provided purely via
  VS Code extensions; no `postCreateCommand` is needed.
- **Pip install flags** — `pip install --break-system-packages --upgrade` (avoids
  the PEP 668 externally-managed-environment error on Debian bookworm).
- **Pip cache mount** — `--mount=type=cache,target=/root/.cache/pip` on the pip
  install `RUN` block.
- **Compiler installs** — `pip build wheel setuptools` only; no application deps.
- **Extensions** — `ms-python.vscode-pylance`, `charliermarsh.ruff`,
  `ms-python.black-formatter`.
- **devcontainer settings** — `python.defaultInterpreterPath: "/usr/local/bin/python3"`;
  `[python].editor.defaultFormatter: "ms-python.black-formatter"`.
- **lint target** — `ruff check .`; **format target** — `black .`
- **clean target** — removes `__pycache__`, `.pytest_cache`, and `*.egg-info`
  directories via `find`; also removes the Docker image.

### .NET-specific (locked 2026-05-15)

- **Base image** — `mcr.microsoft.com/dotnet/aspnet:9.0-bookworm-slim`
- **runtime stage packages** — only `ca-certificates` and `tini`; `libssl3` is
  already present in the aspnet base image and must not be duplicated.
- **SDK version** — `9.0.105`
- **SDK install method** — `dotnet-install.sh` script (not apt), installed to
  `DOTNET_ROOT=/usr/local/dotnet-sdk`; `PATH` extended with that directory.
- **SDK env vars** — `DOTNET_CLI_TELEMETRY_OPTOUT=1` and `DOTNET_NOLOGO=1` set in
  the compiler stage to suppress telemetry prompts and the SDK banner.
- **No `postCreateCommand`** — the .NET SDK ships with all necessary dev tools
  (Roslyn, build, format); nothing extra is needed at container start.
- **Extensions** — `ms-dotnettools.csdevkit`, `jmrog.vscode-nuget-package-manager`.
- **devcontainer settings** — `dotnet.dotnetPath: "/usr/local/dotnet-sdk/dotnet"` so
  the C# Dev Kit resolves the non-standard install location.
- **lint target** — `dotnet format --verify-no-changes`; **format target** — `dotnet format`
- **clean target** — `dotnet clean` (SDK handles build-artifact removal);
  also removes the Docker image.

### Elixir-specific (locked 2026-05-15)

- **Base image** — `erlang:27.3-slim` (provides the BEAM VM and OTP standard
  libraries). Production deployments (`mix release`) need only Erlang, not Elixir.
- **Elixir version** — `1.17.3`
- **Elixir install method** — GitHub zip download
  (`elixir-otp-27.zip`), extracted to `/usr/local/elixir`. No apt package.
- **Elixir env vars** — `ELIXIR_VERSION`, `MIX_HOME=/usr/local/mix`,
  `HEX_HOME=/usr/local/hex`, `PATH=/usr/local/elixir/bin:$PATH`.
- **`unzip` in deps stage** — required by the compiler stage to extract the
  Elixir zip; it is the only Elixir-specific addition to the `deps` package
  list. Retained in `deps` (rather than moved to `compiler` alongside `curl`)
  for symmetry with the rest of the build-tooling that already lives there.
- **Hex and Rebar bootstrapped in compiler stage** — `mix local.hex --force &&
mix local.rebar --force` runs immediately after extraction, before ownership is
  transferred to `vscode`.
- **No `postCreateCommand`** — ElixirLS is provided via extension; no components
  need to be installed at container start.
- **Extension** — `jakebecker.elixir-ls` only.
- **lint target** — `mix credo`; **format target** — `mix format`
- **clean target** — removes only the Docker image (no build artifacts written to
  the host filesystem by default in a Mix project).

### Rust-specific (locked 2026-05-14)

- **Base image** — `debian:bookworm-20250630-slim`
- **Rust toolchain version** — `1.83.0` (latest stable as of session date)
- **Toolchain paths** — `RUSTUP_HOME=/usr/local/rustup`,
  `CARGO_HOME=/usr/local/cargo`, `PATH=/usr/local/cargo/bin:$PATH`
- **rustup install flags** — `--no-modify-path --profile minimal
--default-toolchain 1.83.0`
- **Cargo cache mount** — `--mount=type=cache,target=/usr/local/cargo/registry`
  on the rustup install `RUN`
- **Dev components** — added via
  `rustup component add clippy rustfmt rust-analyzer` in `postCreateCommand`
- **Extension** — `rust-lang.rust-analyzer` only; wired to clippy via
  `"rust-analyzer.check.command": "clippy"` in devcontainer settings

### Foundry-specific (locked 2026-05-16)

- **Base image** — `mcr.microsoft.com/dotnet/aspnet:10.0.8-noble`
- **SDK version** — `10.0.300`
- **SDK install method** — `dotnet-install.sh` script (not apt), installed to
  `DOTNET_ROOT=/usr/local/dotnet-sdk`; `PATH` extended with that directory.
- **SDK env vars** — `DOTNET_CLI_TELEMETRY_OPTOUT=1` and `DOTNET_NOLOGO=1` set in
  the compiler stage.
- **No `postCreateCommand`** — the .NET 10 SDK ships with all necessary dev tools;
  nothing extra is needed at container start.
- **Azure CLI** — added via `ghcr.io/devcontainers/features/azure-cli:1.2.9` in
  `devcontainer.json` (dev-only; not in any Dockerfile stage).
- **Extensions** — `ms-dotnettools.csdevkit`, `jmrog.vscode-nuget-package-manager`.
- **devcontainer settings** — `dotnet.dotnetPath: "/usr/local/dotnet-sdk/dotnet"` so
  the C# Dev Kit resolves the non-standard install location.
- **lint target** — `dotnet format --verify-no-changes`; **format target** — `dotnet format`
- **clean target** — `dotnet clean`; also removes the Docker image.
