#!/usr/bin/env bash
# Ilova ikonkasi va native ochilish ekranini `assets/brand/` vektorlaridan qayta yaratadi.
# Ishga tushirish (Mac terminalida, app/ papkasida): bash tool/gen_brand.sh
set -euo pipefail
cd "$(dirname "$0")/.."

# Paketlar bu fayllarga keraksiz tegadi — oldingi holatini saqlab, oxirida qaytaramiz:
# AndroidManifest (XML qayta formatlanadi), Info.plist (qayta formatlanadi + standart UIStatusBarHidden),
# project.pbxproj (flutter_launcher_icons xatosi: ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = AppIcon).
keep=(android/app/src/main/AndroidManifest.xml ios/Runner/Info.plist ios/Runner.xcodeproj/project.pbxproj)
tmp=$(mktemp -d)
for f in "${keep[@]}"; do mkdir -p "$tmp/$(dirname "$f")" && cp "$f" "$tmp/$f"; done
restore() { for f in "${keep[@]}"; do cp "$tmp/$f" "$f"; done; rm -rf "$tmp"; }
trap restore EXIT

node tool/gen_brand_png.mjs                 # assets/launcher/*.png (Playwright — web/node_modules)
dart run flutter_launcher_icons             # Android mipmap + iOS AppIcon
dart run flutter_native_splash:create       # Android drawable/values + iOS LaunchImage/LaunchScreen

# iOS rang profili yo‘q PNG’ni Display P3 deb o‘qiydi — sRGB belgisini qo‘yamiz (tool/tag_srgb.py).
python3 tool/tag_srgb.py assets/launcher/*.png \
  ios/Runner/Assets.xcassets/LaunchImage.imageset/*.png \
  ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png \
  android/app/src/main/res/mipmap-*/*.png \
  android/app/src/main/res/drawable*/*.png
