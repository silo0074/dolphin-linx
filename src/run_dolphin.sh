#!/usr/bin/env bash
set -euo pipefail

PREFIX="${LINX_PREFIX:-$HOME/.local/linx}"

export XDG_DATA_DIRS="$PREFIX/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
export LD_LIBRARY_PATH="$PREFIX/lib:$PREFIX/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export QT_PLUGIN_PATH="$PREFIX/lib/plugins:$PREFIX/lib64/plugins${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"

if [[ "${LINX_DEBUG:-0}" == "1" ]]; then
    export QT_LOGGING_RULES="*.debug=false;kf.kio.core=true;kf.kiogui=true;kf.kio.core.dirlister=true;org.kde.dolphin.debug=true;kf.kio.workers.filenamesearch.debug=true"
else
    export QT_LOGGING_RULES="*.debug=false"
fi

exec "$PREFIX/bin/dolphin" "$@"
