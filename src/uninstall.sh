#!/usr/bin/env bash
set -euo pipefail

PREFIX="${LINX_PREFIX:-$HOME/.local/linx}"
DESKTOP_FILE="org.kde.dolphin.linx.desktop"
ICON_NAME="org.kde.dolphin.linx"
ICON_REL_PATH="icons/hicolor/256x256/apps/${ICON_NAME}.png"

APPS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
USER_SHARE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"

DESKTOP_DIR="$HOME/Desktop"
if command -v xdg-user-dir >/dev/null 2>&1; then
  DESKTOP_DIR="$(xdg-user-dir DESKTOP)"
fi

PURGE_REPOS=0
if [[ "${1:-}" == "--purge-repos" ]]; then
  PURGE_REPOS=1
fi

echo "Uninstalling LinX..."

# 1. Remove desktop entry and Desktop shortcut
for f in "$APPS_DIR/$DESKTOP_FILE" "$DESKTOP_DIR/$DESKTOP_FILE"; do
  if [[ -e "$f" ]]; then
    rm -f "$f"
    echo "Removed: $f"
  fi
done

# 2. Remove icon files
for icon_file in "$PREFIX/share/$ICON_REL_PATH" "$USER_SHARE_DIR/$ICON_REL_PATH"; do
  if [[ -e "$icon_file" ]]; then
    rm -f "$icon_file"
    echo "Removed: $icon_file"
  fi
done

# 3. Remove install prefix
if [[ -d "$PREFIX" ]]; then
  rm -rf "$PREFIX"
  echo "Removed prefix directory: $PREFIX"
fi

# 4. Refresh desktop & icon caches if available
if command -v update-desktop-database >/dev/null 2>&1 && [[ -d "$APPS_DIR" ]]; then
  update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  [[ -d "$USER_SHARE_DIR/icons/hicolor" ]] && gtk-update-icon-cache -f -t "$USER_SHARE_DIR/icons/hicolor" >/dev/null 2>&1 || true
fi

# 5. Optionally remove cloned module directories in current working directory
REPOS=(
  "linx-kio"
  "linx-baloo"
  "linx-baloo-widgets"
  "linx-kio-extras"
  "linx-ffmpegthumbs"
  "linx-dolphin-app"
)

if [[ "$PURGE_REPOS" -eq 1 ]]; then
  for repo in "${REPOS[@]}"; do
    if [[ -d "$repo" ]]; then
      rm -rf "$repo"
      echo "Removed repository folder: $PWD/$repo"
    fi
  done
fi

echo "LinX uninstall complete."
