#!/usr/bin/env bash
set -euo pipefail

REPO="axler8r/Workbench"
BRANCH="stable"
VALID_STACKS="dotnet elixir foundry python rust"
STACK=""

usage() {
    cat <<EOF
Usage: curl -fsSL https://raw.githubusercontent.com/$REPO/$BRANCH/install.sh | bash -s -- --stack <stack>

Bootstrap a VS Code Dev Container template into the current directory.

Options:
  -s, --stack <stack>   Stack to install: $VALID_STACKS
  -h, --help            Show this help

Files written:
  .devcontainer/Dockerfile
  .devcontainer/devcontainer.json
  .devcontainer/README.md
  Makefile
EOF
    exit 1
}

while [[ $# -gt 0 ]]; do
    case $1 in
        -s|--stack)
            STACK="${2:-}"
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "error: unknown option '$1'" >&2
            usage
            ;;
    esac
done

if [[ -z "$STACK" ]]; then
    echo "error: --stack is required" >&2
    usage
fi

valid=0
for s in $VALID_STACKS; do
    [[ "$STACK" == "$s" ]] && valid=1 && break
done
if [[ $valid -eq 0 ]]; then
    echo "error: unknown stack '$STACK'" >&2
    echo "valid stacks: $VALID_STACKS" >&2
    exit 1
fi

if [[ -d .devcontainer ]]; then
    echo "warning: .devcontainer/ already exists — files will be overwritten" >&2
fi

mkdir -p .devcontainer

echo "Fetching $STACK template..."
curl -fsSL "https://github.com/$REPO/archive/refs/heads/$BRANCH.tar.gz" | \
    tar -xz --strip-components=3 -C .devcontainer/ "*/templates/$STACK/"

mv .devcontainer/Makefile ./Makefile

echo "Done."
echo ""
echo "  code ."
echo "  F1 → Dev Containers: Reopen in Container"
