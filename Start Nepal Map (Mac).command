#!/bin/bash
# Nepal Map launcher for Mac. Double-click it (first time: right-click > Open).
# If macOS says "permission denied", run once in Terminal:
#   chmod +x "Start Nepal Map (Mac).command"

# ---------- find the folder (this file's own location) ----------
HERE="$(cd "$(dirname "$0")" && pwd)"
if [ ! -f "$HERE/app/index.html" ]; then
  echo "Please select the Nepal Map folder (the one that contains \"app\")..."
  PICKED="$(osascript -e 'POSIX path of (choose folder with prompt "Select the NepalMap folder (the one that contains the app folder)")' 2>/dev/null)"
  [ -n "$PICKED" ] && HERE="${PICKED%/}"
fi
cd "$HERE/app" 2>/dev/null || { echo "Could not find the \"app\" folder, so nothing can be started."; read -n 1 -s -r -p "Press any key to close..."; exit 1; }

PORT=8017
URL="http://localhost:$PORT/index.html"
clear

# ---------- first-run setup (runs once, then never again) ----------
if [ ! -f ".setup_done" ]; then
  echo "First run: setting things up. This only happens once."
  echo

  # Remove the "downloaded from the internet" flag so macOS stops blocking the files.
  xattr -dr com.apple.quarantine "$HERE" 2>/dev/null
  chmod +x "$HERE"/Start*.command 2>/dev/null

  if ! command -v python3 >/dev/null 2>&1 || ! python3 --version >/dev/null 2>&1; then
    echo "------------------------------------------------------------"
    echo " Python 3 is needed. macOS is opening its installer now."
    echo " The install command has also been COPIED to your clipboard."
    echo
    echo "  1. Click Install in the window that appeared and wait until it finishes."
    echo "  2. If no window appeared: press Cmd + Space, type Terminal, press Enter,"
    echo "     paste with Cmd + V and press Return."
    echo "  3. Then double-click THIS file again."
    echo "------------------------------------------------------------"
    printf 'xcode-select --install' | pbcopy
    xcode-select --install 2>/dev/null
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
  fi

  # Optional: build the smaller data copies if they are missing and Node.js is installed.
  if [ ! -f "data/min/wards.geojson" ] && command -v node >/dev/null 2>&1; then
    echo "Creating faster data files..."
    node --max-old-space-size=6000 tools/optimize_data.js
  fi

  echo ok > .setup_done
  echo "Setup finished."
  echo
fi

open_browser() {
  if [ -d "/Applications/Google Chrome.app" ]; then open -a "Google Chrome" "$URL"; else open "$URL"; fi
}

# Port 8017 is kept fixed on purpose: saved colours belong to this address.
if lsof -iTCP:$PORT -sTCP:LISTEN >/dev/null 2>&1; then
  echo "Nepal Map is already running, opening it."
  open_browser
  exit 0
fi

echo "Starting Nepal Map at $URL"
echo "Close this window to stop it."
(sleep 2; open_browser) &
python3 server.py "$PORT"
