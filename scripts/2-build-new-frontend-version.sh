#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ -n "$(git -C "$REPO_ROOT" status --porcelain)" ]; then
    echo "Error: working tree is not clean. Commit or stash changes before releasing." >&2
    exit 1
fi

VERSION_WITH_PREFIX="$(git -C "$REPO_ROOT" describe --tags --exact-match --match 'v[0-9]*.[0-9]*.[0-9]*')"
VERSION="${VERSION_WITH_PREFIX#v}"

if ! printf '%s\n' "$VERSION" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
    echo "Error: tag '$VERSION_WITH_PREFIX' is not in vX.Y.Z format." >&2
    exit 1
fi

if [ ! -f "$REPO_ROOT/ui/.env.production" ]; then
    echo "Warning: ui/.env.production not found; Vite will fall back to ui/.env." >&2
fi

IMAGE="santosleijon/daily-noter-frontend:$VERSION"
IMAGE_LATEST="santosleijon/daily-noter-frontend:latest"

printf "\n\nBuilding docker image '%s':\n" "$IMAGE"
podman build -t "$IMAGE" -t "$IMAGE_LATEST" "$REPO_ROOT/ui"

printf "\n\nPushing docker image '%s' to registry:\n" "$IMAGE"
podman push "$IMAGE"
podman push "$IMAGE_LATEST"

