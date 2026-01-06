#!/bin/bash
set -euo pipefail

export SteamAppId=3194360

# === 1) Path configuration ===
# This script is expected to live in: /Formula Legends/Mods/
ModsRoot="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GameBase="$(dirname "$ModsRoot")"
CookerDir="$GameBase/ASC/Binaries/Win64"
CookerExeName="ASCOfflineModsCooker-Win64-Shipping.exe"

# Simple logger (keeps output consistent)
log() {
    echo "[Custom_Linux] $*"
}

# === 2) Locate Proton ===
find_proton() {
    for dir in "$HOME/.steam/steam/steamapps/common" "$HOME/.local/share/Steam/steamapps/common"; do
        [ -d "$dir" ] && candidate=$(find "$dir" -maxdepth 2 -type f -name "proton" | head -n 1)
        if [ -n "$candidate" ]; then echo "$candidate"; return; fi
    done
}
ProtonPath="$(find_proton)"

if [ -z "${ProtonPath:-}" ]; then
    log "ERROR: Proton launcher not found."
    log "Searched under:"
    log "  - $HOME/.steam/steam/steamapps/common"
    log "  - $HOME/.local/share/Steam/steamapps/common"
    log "Install Proton via Steam (e.g. Proton Experimental) or adjust the paths in find_proton()."
    exit 1
fi

if [ ! -d "$CookerDir" ]; then
    log "ERROR: Cooker directory not found: $CookerDir"
    log "Make sure the game files are installed and this script is placed under the game's Mods folder."
    exit 1
fi

if [ ! -f "$CookerDir/$CookerExeName" ]; then
    log "ERROR: Cooker executable not found: $CookerDir/$CookerExeName"
    exit 1
fi

# Proton environment configuration
export STEAM_COMPAT_CLIENT_INSTALL_PATH="$HOME/.local/share/Steam"
export STEAM_COMPAT_DATA_PATH="$STEAM_COMPAT_CLIENT_INSTALL_PATH/steamapps/compatdata/3194360"
mkdir -p "$STEAM_COMPAT_DATA_PATH"

log "--- DEBUG INFO ---"
log "Proton: $ProtonPath"
log "Cooker: $CookerExeName"
log "CookerDir: $CookerDir"
log "Mods path (Linux): $ModsRoot"

# === 3) Proton visibility test (optional but helpful for debugging) ===
echo ""
log "TEST: Listing Mods folder as seen by Proton (drive Z:)..."
# We use 'cmd /c dir' through Proton to verify the Windows process can see the Linux path.
"$ProtonPath" run cmd /c dir "Z:$ModsRoot"
log "------------------"
echo ""

# === 4) Run cooker using a local symlink ===
log "Preparing local symlink (ModsLink)..."
cd "$CookerDir"

cleanup() {
    rm -f ./ModsLink
}
trap cleanup EXIT

# Create a local symlink to avoid long Linux paths that Proton might fail to resolve.
rm -f ./ModsLink
ln -s "$ModsRoot" ./ModsLink

log "Starting cooker (if it finds the files, it may take some time)..."
# Pass a Windows-relative path: .\ModsLink
"$ProtonPath" run "./$CookerExeName" -modsroot=".\ModsLink"

echo ""
log "--- Done ---"
read -r -p "Press ENTER to close..."
