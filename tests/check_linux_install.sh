#!/usr/bin/env bash
# Run in a disposable Linux environment. Set QT_QPA_PLATFORM=xcb under Xvfb for X11.
set -euo pipefail
cd "$(dirname "$0")/.."
sandbox="$(mktemp -d)"
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox/home with spaces"
export XDG_DATA_HOME="$sandbox/data" XDG_CONFIG_HOME="$sandbox/config" XDG_CACHE_HOME="$sandbox/cache"
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-offscreen}" QT_QUICK_BACKEND=software
unset LIQUID_CALENDAR_PYTHON PYTHONPATH FLATPAK_ID
mkdir -p "$HOME"
python3 -V
python3 installieren.py
launcher="$HOME/.local/share/liquid-glass-planner/launch.sh"
entry="$XDG_DATA_HOME/applications/org.jonas.liquidcalendar.desktop"
grep -Fx "Exec=\"$launcher\"" "$entry"
test "$("$launcher" --version)" = "Lyven Calendar $(cat VERSION)"
if [[ "$QT_QPA_PLATFORM" == xcb ]]; then
    python_bin="$(dirname "$launcher")/.venvs/$(cat VERSION)/bin/python"
    "$python_bin" -c 'import ctypes, pathlib, PySide6; ctypes.CDLL(str(pathlib.Path(PySide6.__file__).parent / "Qt/plugins/platforms/libqxcb.so"))'
fi
"$launcher" --smoke-test --screenshot "$sandbox/calendar.png"
test -s "$sandbox/calendar.png"
echo "Installed app rendered on $QT_QPA_PLATFORM."
