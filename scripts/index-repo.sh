#!/bin/bash
# Rebuilds the APT repo index in docs/ from the .debs in docs/debs: Packages (+ .gz/.bz2/.xz), Release, and the signed
# InRelease + Release.gpg. Signing uses the repo key (fingerprint below): either already in your gpg keyring, or passed
# armored in $REPO_GPG_KEY (that's how GitHub Actions does it). Newer apt refuses unsigned repos, so this won't skip signing.
# Works on Linux (WSL) and macOS. Needs dpkg-scanpackages (Debian/Ubuntu: dpkg-dev, macOS: brew install dpkg).
set -e
KEY_FPR="DABD3E8588F55F428A5B1D30BCD8D3FC54EEF2D4"   # public half: docs/utopia.gpg, also shipped in the package
REPO="$(cd "$(dirname "$0")/.." && pwd)/docs"
cd "$REPO"
command -v xz >/dev/null || { echo "Missing xz (sudo apt install xz-utils, or brew install xz)"; exit 1; }
command -v dpkg-scanpackages >/dev/null || { echo "Missing dpkg-scanpackages (sudo apt install dpkg-dev, or brew install dpkg)"; exit 1; }

dpkg-scanpackages -m debs /dev/null > Packages
gzip -9cn Packages > Packages.gz
bzip2 -9c Packages > Packages.bz2
xz -9c Packages > Packages.xz

sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
md5() { if command -v md5sum >/dev/null; then md5sum "$1" | cut -d' ' -f1; else md5 -q "$1"; fi; }
size() { wc -c < "$1" | tr -d ' '; }

{
  echo "Origin: Utopia"
  echo "Label: Utopia"
  echo "Suite: stable"
  echo "Version: 1.0"
  echo "Codename: ios"
  echo "Architectures: iphoneos-arm"
  echo "Components: main"
  echo "Description: Utopia music player for jailbroken iOS 12+"
  echo "Date: $(LC_ALL=C date -u '+%a, %d %b %Y %H:%M:%S +0000')"
  echo "MD5Sum:"
  for f in Packages Packages.gz Packages.bz2 Packages.xz; do echo " $(md5 "$f") $(size "$f") $f"; done
  echo "SHA256:"
  for f in Packages Packages.gz Packages.bz2 Packages.xz; do echo " $(sha256 "$f") $(size "$f") $f"; done
} > Release

# Sign it. A stale signature would break every device, so the old ones go first.
rm -f InRelease Release.gpg
command -v gpg >/dev/null || { echo "Missing gpg"; exit 1; }
if [ -n "$REPO_GPG_KEY" ]; then
  case "$REPO_GPG_KEY" in *"BEGIN PGP PRIVATE KEY BLOCK"*) ;; *)
    echo "REPO_GPG_KEY doesn't hold the private key: paste the whole of PRIVATE-utopia-repo-key.asc, from -----BEGIN to END-----."; exit 1;; esac
  export GNUPGHOME="$(mktemp -d)"; chmod 700 "$GNUPGHOME"
  printf '%s
' "$REPO_GPG_KEY" | gpg --batch --quiet --import
fi
gpg --list-secret-keys "$KEY_FPR" >/dev/null 2>&1 || {
  echo "The repo signing key isn't available. Import it (gpg --import PRIVATE-utopia-repo-key.asc) or set REPO_GPG_KEY."; exit 1; }
gpg --batch --yes --local-user "$KEY_FPR" --digest-algo SHA256 --clearsign -o InRelease Release
gpg --batch --yes --local-user "$KEY_FPR" --digest-algo SHA256 -abs -o Release.gpg Release

echo "Indexed $(ls debs/*.deb 2>/dev/null | wc -l | tr -d ' ') package(s) in docs/"
