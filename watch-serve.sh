#!/usr/bin/env bash

# Return 0 if command $1 exists, 1 otherwise.
function _exists {
    command -v "$1" >/dev/null
}

SCRIPT_PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/$(basename -- "${BASH_SOURCE[0]}")"
REPO_ROOT="$(dirname -- "$SCRIPT_PATH")"
cd "$REPO_ROOT"

if $(_exists mdbook) && $(_exists mdbook-llms) && $(_exists mdbook-strip-frontmatter) && $(_exists hugo); then
    bash "$REPO_ROOT/scripts/build-docs.sh" || exit 1
    bash "$REPO_ROOT/scripts/build-docs.sh" --watch &
    DOCS_PID=$!
    trap "kill $DOCS_PID 2>/dev/null" EXIT INT TERM
    hugo_args=()
    if [[ -n "${HUGO_BIND:-}" ]]; then
        hugo_args=(--bind "$HUGO_BIND")
    fi
    hugo server "${hugo_args[@]}"
    exit 0
fi

# Some pre-requisites are missing, try to use containers
CRT=""
CONTAINER_NAME="zellij-docs:latest"

if $(_exists nix); then
    echo "Trying 'nix develop' to execute script"

    nix develop --command "$SCRIPT_PATH"

    if [[ $? -ne 0 ]] && $(_exists nix-shell); then
        echo "Using 'nix-shell' to execute script instead"

        nix-shell --command "$SCRIPT_PATH"
    fi

elif $(_exists podman); then
    CRT="$(which podman)"
    echo "Using '$CRT' as container runtime"

    $CRT build --tag "$CONTAINER_NAME" -f Containerfile
    $CRT run --rm -it --userns keep-id --user "$(id -u):$(id -g)" -v "$PWD:$PWD:z" -w "$PWD" -p 1313:1313 $CONTAINER_NAME

elif $(_exists docker); then
    CRT="$(which docker)"
    echo "Using '$CRT' as container runtime"

    $CRT build --tag "$CONTAINER_NAME" <Containerfile
    $CRT run --rm -it --user "$(id -u):$(id -g)" -v "$PWD:$PWD" -w "$PWD" -p 1313:1313 $CONTAINER_NAME

else
    echo "You must have installed either of:"
    echo ""
    echo "  - nix"
    echo "  - docker"
    echo "  - podman"
    echo "  - mdbook, mdbook-llms (with mdbook-strip-frontmatter), AND hugo"
    echo ""
    echo "To compile and preview the docs locally."
    exit 1
fi

exit 0
