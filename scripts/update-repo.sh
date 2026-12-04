#!/bin/bash
# Builds the release .deb and refreshes the APT repo in docs/ (served by GitHub Pages at https://txkex.github.io/Utopia-Music-Player/).
# Run it in WSL from the top of the repository:   bash scripts/update-repo.sh
# Needs Theos ($THEOS) plus dpkg-dev:   sudo apt install dpkg-dev bzip2
# You normally don't need this: pushing a version tag makes GitHub build and publish it (.github/workflows/release.yml).
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/src/UtopiaMusicPlayer"
REPO="$ROOT/docs"
BUILD="$HOME/utopia-build"   # Theos builds much faster on the Linux disk than on /mnt/c

for tool in dpkg-scanpackages bzip2; do
  command -v "$tool" >/dev/null || { echo "Missing $tool. Run: sudo apt install dpkg-dev bzip2"; exit 1; }
done
[ -n "$THEOS" ] || { echo "THEOS is not set"; exit 1; }

# 1. Build a release package (no +debug in the version) in a clean copy.
rm -rf "$BUILD" && mkdir -p "$BUILD" && cp -r "$SRC"/. "$BUILD"/
rm -rf "$BUILD/.theos" "$BUILD/packages"
find "$BUILD" -exec touch {} +
( cd "$BUILD" && make clean package FINALPACKAGE=1 )
DEB="$(ls -t "$BUILD"/packages/*.deb | head -1)"
echo "Built $DEB"

# 2. Put it in the repo (older versions stay, so people can downgrade).
mkdir -p "$REPO/debs"
cp "$DEB" "$REPO/debs/"

# 3. Index the packages and write the Release file.
bash "$ROOT/scripts/index-repo.sh"

echo
echo "Repo updated in docs/. Now commit and push:"
echo "  git add docs && git commit -m 'Release' && git push"
