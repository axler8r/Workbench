# /start-stack

Begin a new template session for the specified stack.

Usage: /start-stack $ARGUMENTS
Example: /start-stack python

## Steps

1. Read docs/CONVENTIONS.md in full before writing a single line of code.
2. Confirm the target stack and the files that will be created:
   - `templates/$ARGUMENTS/Dockerfile`
   - `templates/$ARGUMENTS/devcontainer.json`
   - `templates/$ARGUMENTS/Makefile`
   - `templates/$ARGUMENTS/README.md`
3. Generate each file in order: Dockerfile → devcontainer.json → Makefile → README.md.
   Pause after each and ask for confirmation before proceeding to the next.
4. Apply all conventions from docs/CONVENTIONS.md. If a convention is ambiguous or missing,
   state your assumption explicitly before proceeding — do not silently invent one.
5. After all four files are written, run the cross-file consistency checks listed
   in CLAUDE.md automatically and report the results.
6. Do not update docs/CONVENTIONS.md — that is done by /finish-stack.
