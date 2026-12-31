#!/usr/bin/env bash
set -euo pipefail

GITHUB_USER="silo0074"
PREFIX="${LINX_PREFIX:-$HOME/.local/linx}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

DESKTOP_FILE="org.kde.dolphin.linx.desktop"
DESKTOP_TEMPLATE="$REPO_ROOT/assets/$DESKTOP_FILE"
LOGO_SRC="$REPO_ROOT/logo.png"
ICON_NAME="org.kde.dolphin.linx"
ICON_REL_PATH="icons/hicolor/256x256/apps/${ICON_NAME}.png"

# Order matters: core dependencies first, then dependent modules, then Dolphin
REPOS=(
  "linx-kio"
  # "linx-baloo"
  "linx-baloo-widgets"
  "linx-kio-extras"
  "linx-ffmpegthumbs"
  "linx-dolphin-app"
)

for repo in "${REPOS[@]}"; do
  target="$PWD"

  echo ""
  echo "========================================="
  echo $target
  echo ""

  if [[ ! -d "$repo" ]]; then
    echo "=== Cloning repo"
    echo ""
    git clone --branch main "https://github.com/$GITHUB_USER/$repo.git"
  else
    echo "=== Updating local repo"
    echo ""
    git -C "$repo" fetch origin main
    git -C "$repo" reset --hard origin/main
  fi

  echo ""
  echo "=== Compiling"
  echo ""

  cmake -S "$repo" -B "$repo/build" -G Ninja \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_PREFIX_PATH="$PREFIX" \
    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
    -DBUILD_DOC=OFF \
    -DBUILD_TESTING=OFF \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo

  cmake --build "$repo/build"
  cmake --install "$repo/build"
done

APPS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
USER_SHARE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"

install_icon() {
  local share_dir="$1"
  local icon_dest="$share_dir/$ICON_REL_PATH"
  mkdir -p "$(dirname "$icon_dest")"
  cp "$LOGO_SRC" "$icon_dest"
  echo "Icon installed to: $icon_dest"
}

install_desktop_entry() {
  local dest_dir="$1"
  local dest_file="$dest_dir/$DESKTOP_FILE"

  mkdir -p "$dest_dir"
  cp "$DESKTOP_TEMPLATE" "$dest_file"
  sed -i "s|PREFIX_PLACEHOLDER|$PREFIX|g" "$dest_file"
  chmod +x "$dest_file"
}

if [[ -f "$LOGO_SRC" ]]; then
  echo "Installing icon ($ICON_NAME)..."
  install_icon "$PREFIX/share"
  install_icon "$USER_SHARE_DIR"

  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$PREFIX/share/icons/hicolor" >/dev/null 2>&1 || true
    gtk-update-icon-cache -f -t "$USER_SHARE_DIR/icons/hicolor" >/dev/null 2>&1 || true
  fi
else
  echo "Warning: Icon not found at $LOGO_SRC" >&2
fi

if [[ -f "$DESKTOP_TEMPLATE" ]]; then
  echo "Installing desktop entries..."
  DESKTOP_DIR="$HOME/Desktop"
  if command -v xdg-user-dir >/dev/null 2>&1; then
    DESKTOP_DIR="$(xdg-user-dir DESKTOP)"
  fi

  install_desktop_entry "$APPS_DIR"
  install_desktop_entry "$DESKTOP_DIR"

  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
  fi

  echo "Desktop entry installed to: $APPS_DIR/$DESKTOP_FILE"
  echo "Desktop shortcut installed to: $DESKTOP_DIR/$DESKTOP_FILE"
else
  echo "Warning: Desktop template not found at $DESKTOP_TEMPLATE" >&2
fi

echo "LinX installed into $PREFIX"
