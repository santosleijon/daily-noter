#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ -n "$(git -C "$REPO_ROOT" status --porcelain)" ]; then
    echo "Error: working tree is not clean. Commit or stash changes before releasing." >&2
    exit 1
fi

PREVIOUS_VERSION_WITH_PREFIX="$(
    git -C "$REPO_ROOT" tag -l 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname \
        | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' \
        | head -n 1 || true
)"

if [ -z "$PREVIOUS_VERSION_WITH_PREFIX" ]; then
    echo "Error: no existing version tag matching vX.Y.Z found. Create an initial tag first (e.g. git tag v0.0.0)." >&2
    exit 1
fi

PREVIOUS_VERSION="${PREVIOUS_VERSION_WITH_PREFIX#v}"
NEW_VERSION="$(printf '%s\n' "$PREVIOUS_VERSION" | awk -F. -v OFS=. '{$NF = $NF + 1; print}')"
NEW_TAG="v$NEW_VERSION"

printf "\n\nBuilding backend JAR for version '%s':\n" "$NEW_VERSION"
mvn -f "$REPO_ROOT/pom.xml" clean package

IMAGE="santosleijon/daily-noter-backend:$NEW_VERSION"
IMAGE_LATEST="santosleijon/daily-noter-backend:latest"

printf "\n\nBuilding docker image '%s':\n" "$IMAGE"
podman build -t "$IMAGE" -t "$IMAGE_LATEST" "$REPO_ROOT"

printf "\n\nPushing docker image '%s' to registry:\n" "$IMAGE"
podman push "$IMAGE"
podman push "$IMAGE_LATEST"

printf "\n\nTagging latest Git commit with '%s' and pushing tag:\n" "$NEW_TAG"
git -C "$REPO_ROOT" tag "$NEW_TAG"
git -C "$REPO_ROOT" push origin "$NEW_TAG"

