#!/usr/bin/env bash
set -euo pipefail

GITHUB_USER="silo0074"
PREFIX="${LINX_PREFIX:-$HOME/.local/linx}"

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

  if [[ ! -d "$repo" ]]; then
    git clone --branch main "https://github.com/$GITHUB_USER/$repo.git"
  else
    git -C "$repo" pull --ff-only origin main
  fi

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

echo "LinX installed into $PREFIX"
