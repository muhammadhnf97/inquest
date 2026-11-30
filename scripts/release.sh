#!/usr/bin/env bash
# Cut a release: tag HEAD and push — release.yml + goreleaser do the rest.
# Usage: ./scripts/release.sh v0.2.0
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:-}"
if [[ ! "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "usage: $0 vMAJOR.MINOR.PATCH   (e.g. v0.2.0)" >&2
  exit 2
fi

# refuse to tag a dirty tree or detached HEAD
if [[ -n "$(git status --porcelain)" ]]; then
  echo "working tree is dirty — commit or stash first" >&2
  git status --short >&2
  exit 1
fi
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [[ "$BRANCH" != "main" ]]; then
  echo "not on main (on '$BRANCH') — release from main" >&2
  exit 1
fi
if git rev-parse "$VERSION" >/dev/null 2>&1; then
  echo "tag $VERSION already exists" >&2
  exit 1
fi

git tag "$VERSION"
git push origin main
git push origin "$VERSION"

echo ""
echo "tag $VERSION pushed — goreleaser is building."
echo "watch: https://github.com/muhammadhnf97/inquest/actions"
