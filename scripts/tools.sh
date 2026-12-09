#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

if ! command -v asdf >/dev/null 2>&1; then
    echo "error: asdf not found. See README prerequisites." >&2
    exit 1
fi

if [[ ! -f .tool-versions ]]; then
    echo "error: .tool-versions not found." >&2
    exit 1
fi

tools=$(awk 'NF {print $1}' .tool-versions)

for tool in $tools; do
    if asdf plugin list | grep -qx "$tool"; then
        echo "$tool: plugin already installed"
        continue
    fi

    echo "$tool: adding plugin"
    if ! asdf plugin add "$tool"; then
        echo "error: $tool in not in the asdf plugin index." >&2
        echo "add it manually with 'asdf plugin add $tool <git-url>' and rerun.'" >&2
        exit 1
    fi
done

echo "installing versions from .tool-versions"
asdf install
asdf reshim
