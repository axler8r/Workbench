# /check-stack

Run the cross-file consistency checklist against a completed template.

Usage: /check-stack $ARGUMENTS
Example: /check-stack python

## Checklist

Read the four files in `templates/$ARGUMENTS/` and verify each item.
Report PASS or FAIL for every item; list specific line references for failures.

- [ ] No dev tool appears in both the Dockerfile and devcontainer.json
- [ ] `help` is the default Makefile target
- [ ] Every Makefile target (`help build run test lint format clean`) is present
- [ ] Every Makefile target is documented in the README with a one-line description
- [ ] Every extension in devcontainer.json has a justification in the README
- [ ] Dockerfile contains LABEL entries for `maintainer`, `stack`, and `layer`
- [ ] All image references in the Dockerfile are pinned to an explicit version (no `latest`)
- [ ] All feature references in devcontainer.json are pinned to exact semver (no `latest`)
- [ ] `--mount=type=cache` is used on every package manager cache directive
- [ ] No dev-only tooling (linters, formatters, debuggers, language servers) in the Dockerfile
- [ ] devcontainer.json references the project Dockerfile as its build source
- [ ] lint and format Makefile targets are no-ops when run outside the Dev Container
