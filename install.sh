#!/usr/bin/env bash
# Builds ~/Applications/dotSlop.app so .slop files can be opened by double-click / "Open With".
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
chmod +x "$here/slop"
app="$HOME/Applications/dotSlop.app"
mkdir -p "$HOME/Applications"
rm -rf "$app"

osacompile -o "$app" -e "
on open theFiles
  repeat with f in theFiles
    do shell script quoted form of \"$here/slop\" & \" \" & quoted form of POSIX path of f & \" >/dev/null 2>&1 &\"
  end repeat
end open
on run
  display dialog \"Open a .slop file with this app.\" buttons {\"OK\"}
end run"

plist="$app/Contents/Info.plist"
pb=/usr/libexec/PlistBuddy
"$pb" -c "Add :LSUIElement bool true" "$plist" 2>/dev/null || true
"$pb" -c "Delete :CFBundleDocumentTypes" "$plist" 2>/dev/null || true
"$pb" -c "Add :CFBundleDocumentTypes array" "$plist"
"$pb" -c "Add :CFBundleDocumentTypes:0 dict" "$plist"
"$pb" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeName string Slop App" "$plist"
"$pb" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeRole string Viewer" "$plist"
"$pb" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeExtensions array" "$plist"
"$pb" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeExtensions:0 string slop" "$plist"
"$pb" -c "Add :CFBundleDocumentTypes:0:LSHandlerRank string Owner" "$plist"

/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
echo "Installed $app"
echo "Right-click a .slop file → Get Info → Open with: dotSlop → Change All…"
