#!/bin/bash
# ---------------------------------------------------------------------------
# CS2 on macOS — Wine Staging + DXVK-macOS + MoltenVK Setup Script (Unofficial)
#
# DISCLAIMER:
#   Unofficial community script. Not affiliated with or endorsed by Valve,
#   Steam, Wine, DXVK, or Apple. Provided "AS IS" with zero warranty or
#   liability. Using Wine/DXVK on VAC-protected servers may trigger VAC
#   errors or permanent account bans — use offline mode (-insecure) for safe
#   testing.
#
# WHAT THIS SCRIPT DOES:
#   1. Verifies Apple Silicon + Rosetta 2 + Homebrew.
#   2. Installs Wine Staging (brew cask wine@staging).
#   3. Creates a clean 64-bit Wine prefix and configures CSMT.
#   4. Downloads DXVK-macOS from GitHub Releases and sets d3d11/d3d10core
#      native DLL overrides.
#   5. Downloads the official Steam installer from Valve's CDN.
#
# WHAT THIS REPOSITORY DOES NOT CONTAIN:
#   Zero game files, zero Steam binaries, zero DXVK binaries, zero Apple GPTK
#   files. Everything is fetched directly from official upstream sources.
# ---------------------------------------------------------------------------
set -euo pipefail

PREFIX="${WINEPREFIX:-$HOME/CS2MacLauncher/wine-prefix}"
DXVK_TAG="${DXVK_TAG:-v1.10.3-20230507-repack}"
DXVK_ARCHIVE="dxvk-macOS-async-${DXVK_TAG}.tar.gz"
DXVK_URL="${DXVK_URL:-https://github.com/Gcenx/DXVK-macOS/releases/download/${DXVK_TAG}/${DXVK_ARCHIVE}}"
STEAM_URL="https://cdn.fastly.steamstatic.com/client/installer/SteamSetup.exe"

CACHE="$(mktemp -d)"
trap 'rm -rf "$CACHE"' EXIT

say() { printf '\n==> %s\n' "$1"; }
die() { printf 'Error: %s\n' "$1" >&2; exit 1; }

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

# 1) Platform, Rosetta 2, and Homebrew checks
if [ "$(uname -s)" != "Darwin" ]; then
  die "This script is intended for macOS (Apple Silicon)."
fi

if [ "$(uname -m)" = "arm64" ]; then
  if ! arch -x86_64 /usr/bin/true >/dev/null 2>&1; then
    die "Rosetta 2 is required. Install it first with: softwareupdate --install-rosetta --agree-to-license"
  fi
fi

command -v brew >/dev/null 2>&1 || die "Homebrew is required: https://brew.sh"

# 2) Install Wine Staging
say "Checking Wine Staging (brew install --cask wine@staging)..."
if [ ! -x "/Applications/Wine Staging.app/Contents/Resources/wine/bin/wine" ]; then
  brew list --cask wine@staging >/dev/null 2>&1 || brew install --cask wine@staging
fi

WINE="/Applications/Wine Staging.app/Contents/Resources/wine/bin/wine"
WINESERVER="/Applications/Wine Staging.app/Contents/Resources/wine/bin/wineserver"
if [ ! -x "$WINE" ]; then
  WINE="$(command -v wine || true)"
  WINESERVER="$(command -v wineserver || true)"
fi
[ -x "$WINE" ] || die "Wine binary not found after installation."
say "Using Wine: $("$WINE" --version)"

# 3) Initialize 64-bit Wine prefix
export WINEPREFIX="$PREFIX"
export WINEARCH="win64"
export WINEDEBUG="-all"

say "Initializing 64-bit Wine prefix: $PREFIX"
mkdir -p "$PREFIX" "$PREFIX/dxvk-cache"
"$WINE" wineboot --init >/dev/null 2>&1 || true
[ -x "$WINESERVER" ] && "$WINESERVER" -w >/dev/null 2>&1 || true

# Enable Wine CSMT for Direct3D command stream multithreading
"$WINE" reg add 'HKCU\Software\Wine\Direct3D' /v csmt /t REG_DWORD /d 3 /f >/dev/null 2>&1 || true

# 4) Install DXVK-macOS (DirectX 11 -> Vulkan -> MoltenVK -> Metal)
say "Downloading DXVK-macOS (${DXVK_TAG}) from github.com/Gcenx/DXVK-macOS..."
curl -fsSL "$DXVK_URL" -o "$CACHE/dxvk.tar.gz"
tar -xzf "$CACHE/dxvk.tar.gz" -C "$CACHE"

SYS32="$PREFIX/drive_c/windows/system32"
[ -d "$SYS32" ] || die "Wine system32 directory not found: $SYS32"

D3D11_DLL="$(find "$CACHE" -path '*/x64/d3d11.dll' -type f | head -n 1)"
D3D10_DLL="$(find "$CACHE" -path '*/x64/d3d10core.dll' -type f | head -n 1)"
[ -n "$D3D11_DLL" ] && [ -n "$D3D10_DLL" ] || die "Expected x64 DXVK DLLs (d3d11.dll, d3d10core.dll) not found in archive."

cp "$D3D11_DLL" "$SYS32/d3d11.dll"
cp "$D3D10_DLL" "$SYS32/d3d10core.dll"

for dll in d3d11 d3d10core; do
  "$WINE" reg add 'HKCU\Software\Wine\DllOverrides' /v "$dll" /d native /f >/dev/null 2>&1
done
say "Installed DXVK-macOS and configured native DLL overrides (d3d11, d3d10core)."

# 5) Install Steam into the Wine prefix (official Valve CDN)
STEAM_EXE="$PREFIX/drive_c/Program Files (x86)/Steam/steam.exe"
if [ ! -f "$STEAM_EXE" ]; then
  say "Downloading official SteamSetup.exe from Valve CDN..."
  curl -fsSL "$STEAM_URL" -o "$CACHE/SteamSetup.exe"
  say "Running Steam installer inside prefix..."
  "$WINE" "$CACHE/SteamSetup.exe" /S || "$WINE" "$CACHE/SteamSetup.exe" || true
else
  say "Steam is already installed: $STEAM_EXE"
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cat <<EOF

==> Setup complete! Next steps:
    1) Launch Steam to install CS2 (App ID 730) with your own Steam account:
         bash "$SCRIPT_DIR/launch.sh" --steam-only
    2) Launch CS2 in safe offline practice mode (-insecure, VAC disabled):
         bash "$SCRIPT_DIR/launch.sh"
    3) Optional — create a clickable macOS .app shortcut:
         bash "$SCRIPT_DIR/make-app.sh"

WARNING: Online mode (--online) activates VAC over Wine/DXVK and carries a risk
of VAC errors or account bans. Use offline mode (-insecure) for safe testing.
EOF
