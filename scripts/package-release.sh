#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
PKG="$DIST/ntfs-rw-mac-kit"

rm -rf "$PKG"
mkdir -p "$PKG/scripts"
mkdir -p "$PKG/docs"

cp "$ROOT"/README.md "$PKG"/README.md
cp "$ROOT"/LICENSE "$PKG"/LICENSE
cp "$ROOT"/scripts/*.command "$PKG"/scripts/
cp "$ROOT"/docs/*.md "$PKG"/docs/
chmod +x "$PKG"/scripts/*.command

cd "$DIST"
rm -f ntfs-rw-mac-kit.zip
zip -r ntfs-rw-mac-kit.zip ntfs-rw-mac-kit >/dev/null
print -r -- "$DIST/ntfs-rw-mac-kit.zip"
