# /finish-stack

Capture any new conventions from this session into DECISIONS.md before closing.

Usage: /finish-stack $ARGUMENTS
Example: /finish-stack python

## Steps

1. Read the current DECISIONS.md.
2. Review the four files just written in `templates/$ARGUMENTS/`.
3. Identify any implicit decisions made during generation that are not yet recorded:
   - Exact base image versions chosen
   - Makefile variable names and defaults
   - Feature version strings
   - README formatting choices
   - Any stack-specific workarounds or rationale
4. Append these as new bullet points under "Locked Conventions" in DECISIONS.md.
   Be specific and concrete — vague notes are useless next session.
5. Update the Status table in DECISIONS.md to mark this stack as complete.
6. Print a summary of everything added so the human can review before committing.
