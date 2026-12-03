#!/data/data/com.termux/files/usr/bin/bash
# Chạy trong thư mục dự án (liquid_glass_kit) trên Termux:
#   bash setup_termux.sh
# Script sẽ: cài git + gh, đăng nhập GitHub, tạo repo ZuanHinh/liquid-glass-kit,
# đẩy code lên, theo dõi workflow rồi tải APK về thư mục Download.
set -euo pipefail

GH_USER="ZuanHinh"
REPO="liquid-glass-kit"

echo "==> Cài công cụ cần thiết"
pkg update -y
pkg install -y git gh

if ! gh auth status >/dev/null 2>&1; then
  echo "==> Đăng nhập GitHub (chọn GitHub.com > HTTPS > Login with a web browser hoặc dán token)"
  gh auth login
fi
gh auth setup-git

git config user.name  >/dev/null 2>&1 || git config --global user.name  "$GH_USER"
git config user.email >/dev/null 2>&1 || git config --global user.email "$GH_USER@users.noreply.github.com"

echo "==> Tạo commit"
[ -d .git ] || git init -b main
git add -A
git commit -m "Liquid Glass Kit: ban dau" || true
git branch -M main

echo "==> Tạo repo $GH_USER/$REPO và đẩy code (workflow sẽ tự chạy)"
if gh repo view "$GH_USER/$REPO" >/dev/null 2>&1; then
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$GH_USER/$REPO.git"
  git push -u origin main
else
  gh repo create "$GH_USER/$REPO" --public --source=. --remote=origin --push
fi

echo "==> Chờ workflow bắt đầu"
sleep 8
RUN_ID=$(gh run list -R "$GH_USER/$REPO" --workflow build-apk.yml --limit 1 --json databaseId --jq '.[0].databaseId')
gh run watch "$RUN_ID" -R "$GH_USER/$REPO" --exit-status

echo "==> Tải APK"
mkdir -p ~/storage/downloads 2>/dev/null || true
OUT="$HOME/LiquidGlassKit-apk"
rm -rf "$OUT"
gh run download "$RUN_ID" -R "$GH_USER/$REPO" -n LiquidGlassKit-apk -D "$OUT"

if [ -d ~/storage/downloads ]; then
  cp "$OUT/LiquidGlassKit.apk" ~/storage/downloads/LiquidGlassKit.apk
  echo "Xong! APK ở: Download/LiquidGlassKit.apk"
else
  echo "Xong! APK ở: $OUT/LiquidGlassKit.apk"
  echo "Mẹo: chạy 'termux-setup-storage' để chép APK ra thư mục Download."
fi
