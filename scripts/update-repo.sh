#!/bin/bash
# Builds the release .deb and refreshes the APT repo in docs/ (served by GitHub Pages at https://txkex.github.io/Utopia-Music-Player/).
# Run it in WSL from the top of the repository:   bash scripts/update-repo.sh
# Needs Theos ($THEOS) plus dpkg-dev and apt-utils:   sudo apt install dpkg-dev apt-utils bzip2
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/src/UtopiaMusicPlayer"
REPO="$ROOT/docs"
BUILD="$HOME/utopia-build"   # Theos builds much faster on the Linux disk than on /mnt/c

for tool in dpkg-scanpackages apt-ftparchive bzip2; do
  command -v "$tool" >/dev/null || { echo "Missing $tool. Run: sudo apt install dpkg-dev apt-utils bzip2"; exit 1; }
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
cd "$REPO"
dpkg-scanpackages -m debs /dev/null > Packages
gzip -9kf Packages
bzip2 -9kf Packages
apt-ftparchive -o APT::FTPArchive::Release::Origin="Utopia" -o APT::FTPArchive::Release::Label="Utopia" -o APT::FTPArchive::Release::Suite="stable" -o APT::FTPArchive::Release::Version="1.0" -o APT::FTPArchive::Release::Codename="ios" -o APT::FTPArchive::Release::Architectures="iphoneos-arm" -o APT::FTPArchive::Release::Components="main" -o APT::FTPArchive::Release::Description="Utopia music player for jailbroken iOS" release . > Release

echo
echo "Repo updated in docs/. Now commit and push:"
echo "  git add docs && git commit -m 'Release' && git push"
