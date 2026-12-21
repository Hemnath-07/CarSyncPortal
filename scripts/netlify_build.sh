#!/usr/bin/env bash
set -euo pipefail

FLUTTER_CHANNEL="${FLUTTER_CHANNEL:-stable}"
FLUTTER_DIR="${NETLIFY_CACHE_DIR:-$HOME/.cache}/flutter-${FLUTTER_CHANNEL}"

if [ -d "$FLUTTER_DIR/.git" ]; then
  echo "==> Reusing cached Flutter SDK ($FLUTTER_CHANNEL) at $FLUTTER_DIR"
else
  echo "==> Cloning Flutter SDK ($FLUTTER_CHANNEL) into $FLUTTER_DIR"
  mkdir -p "$(dirname "$FLUTTER_DIR")"
  git clone https://github.com/flutter/flutter.git --depth 1 -b "$FLUTTER_CHANNEL" "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"

echo "==> Configuring Flutter Web"
flutter --version
flutter config --enable-web --no-analytics
flutter precache --web

echo "==> Installing Dart/Flutter dependencies"
flutter pub get

echo "==> Building Flutter Web release bundle"
flutter build web --release --base-href /

# Guarantee SPA redirect rule is present in build/web for clean URLs
if [ -f "web/_redirects" ] && [ ! -f "build/web/_redirects" ]; then
  cp "web/_redirects" "build/web/_redirects"
fi

if [ ! -f "build/web/index.html" ]; then
  echo "ERROR: build/web/index.html was not generated." >&2
  exit 1
fi

echo "==> Netlify Flutter Web build complete: build/web"
