# /build-root

Generate the top-level repository files. Run only after all five stack templates
are complete and their entries in docs/CONVENTIONS.md are up to date.

## Files to generate

1. `Makefile` — iterates across all five templates for `build`, `test`, and `clean`
2. `README.md` — root overview referencing all five templates; documents repo structure
3. `.devcontainer/devcontainer.json` — meta-project Dev Container for working on the
   templates themselves

## Rules

- Root Makefile delegates to each `templates/<stack>/Makefile` using a loop.
  It must support the same `build`, `test`, and `clean` targets at minimum.
- Root README structure: overview, repo layout, prerequisites, per-stack quick links,
  contributing notes.
- Meta devcontainer should be minimal — just enough to edit Dockerfiles and Makefiles
  comfortably (shell, Docker-in-Docker or Docker-outside-Docker, editor extensions for
  Dockerfile and Makefile).
- Read docs/CONVENTIONS.md before generating anything.
