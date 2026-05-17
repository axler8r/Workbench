# Promote Foundry Template Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Promote the `foundry` template to full parity with the four established stacks by updating install scripts and all documentation.

**Architecture:** Four targeted file edits — install scripts get `foundry` added to their allowlist; `.github/README.md` gains a foundry row in the templates table; `.claude/CLAUDE.md` and `.claude/DECISIONS.md` are updated to reflect five stacks. No new files are created.

**Tech Stack:** Bash, PowerShell, Markdown

---

## File Map

| File | Change |
|------|--------|
| `install.sh` | Add `foundry` to `VALID_STACKS` |
| `install.ps1` | Add `foundry` to `[ValidateSet(...)]` |
| `.github/README.md` | Add foundry row to Templates table; update "four" → "five" |
| `.claude/CLAUDE.md` | Update stack count; add foundry to per-stack tables; update quality standards and implementation order |
| `.claude/DECISIONS.md` | Add foundry to Status table |

---

### Task 1: Update install.sh

**Files:**
- Modify: `install.sh:6`

- [ ] **Step 1: Edit VALID_STACKS**

Replace line 6:
```bash
VALID_STACKS="dotnet elixir python rust"
```
with:
```bash
VALID_STACKS="dotnet elixir foundry python rust"
```

- [ ] **Step 2: Verify the change**

Run:
```sh
bash install.sh --help
```
Expected output contains: `dotnet elixir foundry python rust`

- [ ] **Step 3: Verify foundry is accepted**

Run:
```sh
bash install.sh --stack invalid 2>&1 | grep "valid stacks"
```
Expected output: `valid stacks: dotnet elixir foundry python rust`

- [ ] **Step 4: Commit**

```bash
git add install.sh
git commit -m "feat(install): add foundry to install.sh stack allowlist"
```

---

### Task 2: Update install.ps1

**Files:**
- Modify: `install.ps1:4`

- [ ] **Step 1: Edit ValidateSet**

Replace line 4:
```powershell
    [ValidateSet('dotnet', 'elixir', 'python', 'rust')]
```
with:
```powershell
    [ValidateSet('dotnet', 'elixir', 'foundry', 'python', 'rust')]
```

- [ ] **Step 2: Verify the change**

Run:
```sh
grep -n "ValidateSet" install.ps1
```
Expected output:
```
4:    [ValidateSet('dotnet', 'elixir', 'foundry', 'python', 'rust')]
```

- [ ] **Step 3: Commit**

```bash
git add install.ps1
git commit -m "feat(install): add foundry to install.ps1 stack allowlist"
```

---

### Task 3: Update .github/README.md

**Files:**
- Modify: `.github/README.md:1,14`

- [ ] **Step 1: Add foundry to the Templates table**

The current table (lines 8–14) lists four stacks. Replace the table with one that includes foundry (alphabetical, consistent with the install-script order):

```markdown
| Stack   | Directory             | Base image                                      | Compiler layer                       |
| ------- | --------------------- | ----------------------------------------------- | ------------------------------------ |
| .NET    | `templates/dotnet`    | `mcr.microsoft.com/dotnet/aspnet:9.0-...`       | .NET SDK 9 via dotnet-install        |
| Elixir  | `templates/elixir`    | `erlang:27.3-slim`                              | Elixir 1.17.3 + Mix                  |
| Foundry | `templates/foundry`   | `mcr.microsoft.com/dotnet/aspnet:10.0.8-noble`  | .NET SDK 10.0.300 via dotnet-install |
| Python  | `templates/python`    | `python:3.13-slim-bookworm`                     | pip + build tools                    |
| Rust    | `templates/rust`      | `debian:bookworm-20250630-slim`                 | rustup + cargo 1.83.0                |
```

- [ ] **Step 2: Update opening prose**

Line 3 reads:
```
Production-quality VS Code Dev Container skeletons for four language stacks.
```
Replace with:
```
Production-quality VS Code Dev Container skeletons for five language stacks.
```

- [ ] **Step 3: Update install example prose**

Line 38 reads:
```
Replace `rust` with `python`, `dotnet`, or `elixir` as needed.
```
Replace with:
```
Replace `rust` with `dotnet`, `elixir`, `foundry`, or `python` as needed.
```

- [ ] **Step 4: Verify no stale "four" references remain**

Run:
```sh
grep -n "four" .github/README.md
```
Expected: no output.

- [ ] **Step 5: Commit**

```bash
git add .github/README.md
git commit -m "docs(readme): add foundry to templates table and usage examples"
```

---

### Task 4: Update .claude/CLAUDE.md

**Files:**
- Modify: `.claude/CLAUDE.md`

- [ ] **Step 1: Update the opening description**

Replace:
```markdown
A collection of four production-quality **VS Code Dev Container** skeletons,
one per language stack: `.NET`, `Elixir`, `Python`, `Rust`.
```
with:
```markdown
A collection of five production-quality **VS Code Dev Container** skeletons,
one per language stack: `.NET`, `Elixir`, `Foundry`, `Python`, `Rust`.
```

- [ ] **Step 2: Add foundry to the per-stack base images table**

The current table has four rows under `## Dockerfile layer strategy`. Add the foundry row (alphabetical):

```markdown
| Stack   | Runtime base                                  | Compiler layer                       |
|---------|-----------------------------------------------|--------------------------------------|
| .NET    | `mcr.microsoft.com/dotnet/aspnet`             | `dotnet-sdk` (multi-stage)           |
| Elixir  | `erlang` (OTP)                                | `elixir` + Mix                       |
| Foundry | `mcr.microsoft.com/dotnet/aspnet` (noble/10)  | .NET SDK 10 via dotnet-install.sh    |
| Python  | `python:slim`                                 | Full CPython + pip                   |
| Rust    | `debian:bookworm-slim`                        | `rustup` + `cargo`                   |
```

- [ ] **Step 3: Add foundry to the per-stack features/extensions table**

Under `## devcontainer.json rules`, add foundry row (alphabetical):

```markdown
| Stack   | Features                                                                                         | Extensions                                                           |
|---------|--------------------------------------------------------------------------------------------------|----------------------------------------------------------------------|
| .NET    | `ghcr.io/devcontainers/features/dotnet`                                                          | `ms-dotnettools.csdevkit`, `jmrog.vscode-nuget-package-manager`      |
| Elixir  | `ghcr.io/devcontainers-contrib/features/elixir`                                                  | `jakebecker.elixir-ls`                                               |
| Foundry | `ghcr.io/devcontainers/features/azure-cli:1.2.9`                                                 | `ms-dotnettools.csdevkit`, `jmrog.vscode-nuget-package-manager`      |
| Python  | `ghcr.io/devcontainers/features/python`                                                          | `ms-python.vscode-pylance`, `charliermarsh.ruff`, `ms-python.black-formatter` |
| Rust    | `ghcr.io/devcontainers/features/rust`                                                            | `rust-lang.rust-analyzer`                                            |
```

- [ ] **Step 4: Update quality standards line**

Replace:
```
- Consistent naming conventions, label schemas, and formatting across all four templates
```
with:
```
- Consistent naming conventions, label schemas, and formatting across all five templates
```

- [ ] **Step 5: Update implementation order section**

Replace the implementation order section:
```markdown
## Implementation order

1. Python (simplest layer story)
2. Rust (leaner runtime, good contrast)
3. .NET (multi-stage build variation)
4. Elixir (most nuanced BEAM/Mix distinction)

Top-level files (`Makefile`, `README.md`, `.devcontainer/`) are written last,
once all four templates are complete.
```
with:
```markdown
## Implementation order

1. Python (simplest layer story)
2. Rust (leaner runtime, good contrast)
3. .NET (multi-stage build variation)
4. Elixir (most nuanced BEAM/Mix distinction)
5. Foundry (Azure AI Foundry specialisation of .NET)

Top-level files (`Makefile`, `README.md`, `.devcontainer/`) are written last,
once all five templates are complete.
```

- [ ] **Step 6: Verify no stale "four" references remain**

Run:
```sh
grep -n "four" .claude/CLAUDE.md
```
Expected: no output.

- [ ] **Step 7: Commit**

```bash
git add .claude/CLAUDE.md
git commit -m "docs(claude): add foundry to per-stack tables and update stack count"
```

---

### Task 5: Update .claude/DECISIONS.md

**Files:**
- Modify: `.claude/DECISIONS.md:9–14`

- [ ] **Step 1: Add foundry to the Status table**

The current Status table has four rows. Add a foundry row:

```markdown
| Stack   | Status   | Session notes                                                     |
| ------- | -------- | ----------------------------------------------------------------- |
| Python  | Complete | Language-runtime base; pip build tools in compiler stage          |
| Rust    | Complete | First stack — established all baseline conventions                |
| .NET    | Complete | aspnet base image; SDK via dotnet-install.sh script               |
| Elixir  | Complete | BEAM/OTP base; Elixir installed from GitHub zip                   |
| Foundry | Complete | .NET 10 specialisation; azure-cli feature; no postCreateCommand   |
```

- [ ] **Step 2: Add Foundry-specific locked conventions**

At the end of the file, add:

```markdown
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
```

- [ ] **Step 3: Verify the additions**

Run:
```sh
grep -n "Foundry\|foundry" .claude/DECISIONS.md
```
Expected: lines in the Status table and the new Foundry-specific section.

- [ ] **Step 4: Commit**

```bash
git add .claude/DECISIONS.md
git commit -m "docs(decisions): record foundry template as complete"
```
