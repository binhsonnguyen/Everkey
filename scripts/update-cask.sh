#!/bin/bash
# Trỏ Homebrew cask tới một bản đã có trên GitHub Releases, rồi push lên tap.
# release.sh tự gọi script này. Chạy tay khi bước cập nhật cask bị lỗi giữa chừng:
#   bash scripts/update-cask.sh 0.2.5
set -euo pipefail

VERSION="${1:?Cách dùng: bash scripts/update-cask.sh <version>}"
REPO="binhsonnguyen/Everkey"
TAP_REMOTE="${EVERKEY_TAP_REMOTE:-git@github.com:binhsonnguyen/homebrew-everkey.git}"
DMG_NAME="Everkey-$VERSION.dmg"

# Lấy sha256 của file người dùng thực sự tải về, không phải file trong dist/ (có thể đã build lại)
SHA256="$(gh release view "v$VERSION" -R "$REPO" --json assets \
  --jq ".assets[] | select(.name == \"$DMG_NAME\") | .digest" | sed 's/^sha256://')"
[[ "$SHA256" =~ ^[0-9a-f]{64}$ ]] || { echo "❌ Release v$VERSION không có $DMG_NAME kèm sha256"; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
git clone -q "$TAP_REMOTE" "$WORK/tap"
cd "$WORK/tap"

CASK="Casks/everkey.rb"
sed -i '' -E \
  -e "s/^  version \".*\"/  version \"$VERSION\"/" \
  -e "s/^  sha256 \".*\"/  sha256 \"$SHA256\"/" "$CASK"
grep -qxF "  version \"$VERSION\"" "$CASK" && grep -qxF "  sha256 \"$SHA256\"" "$CASK" \
  || { echo "❌ Không sửa được version/sha256 trong $CASK"; exit 1; }

if git diff --quiet; then
  echo "✅ Cask đã ở $VERSION, không cần cập nhật."
  exit 0
fi
git commit -qam "Cask: everkey $VERSION"
git push -q origin HEAD
echo "✅ Cask đã cập nhật lên $VERSION."
