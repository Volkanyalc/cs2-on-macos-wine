#!/bin/bash
# ---------------------------------------------------------------------------
# CS2 on macOS — Wine Staging + DXVK-macOS Launcher (Unofficial)
#
# Defaults to SAFE OFFLINE MODE (-insecure, VAC disabled).
# Passing --online activates VAC over Wine/DXVK — strictly at your own risk!
# ---------------------------------------------------------------------------
set -euo pipefail

PREFIX="${WINEPREFIX:-$HOME/CS2MacLauncher/wine-prefix}"
STEAM_EXE="$PREFIX/drive_c/Program Files (x86)/Steam/steam.exe"
MODE="offline"

usage() {
  cat <<'EOF'
Usage: bash launch.sh [--offline | --online | --steam-only] [-- <extra CS2 args>]

Modes:
  --offline      (Default) Launch CS2 with -insecure (VAC disabled — safe for local bots/benchmarks)
  --online       Launch CS2 with VAC enabled — AT YOUR OWN RISK (may trigger VAC kicks or bans)
  --steam-only   Launch Steam UI inside the Wine prefix (for installing/updating CS2)
  -h, --help     Show this help message

Environment variables:
  WINEPREFIX     Wine prefix directory (default: ~/CS2MacLauncher/wine-prefix)
  DXVK_HUD       DXVK overlay (default: fps; set to 'none' to hide)
  WINEDEBUG      Wine debug channels (default: -all)
EOF
}

EXTRA_ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --offline)    MODE="offline"; shift ;;
    --online)     MODE="online"; shift ;;
    --steam-only) MODE="steam"; shift ;;
    -h|--help)    usage; exit 0 ;;
    --)           shift; EXTRA_ARGS+=("$@"); break ;;
    *)            EXTRA_ARGS+=("$1"); shift ;;
  esac
done

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
WINE="/Applications/Wine Staging.app/Contents/Resources/wine/bin/wine"
WINESERVER="/Applications/Wine Staging.app/Contents/Resources/wine/bin/wineserver"
if [ ! -x "$WINE" ]; then
  WINE="$(command -v wine || true)"
  WINESERVER="$(command -v wineserver || true)"
fi
[ -x "$WINE" ] || { echo "Error: Wine Staging not found. Run: bash install.sh" >&2; exit 1; }
[ -f "$STEAM_EXE" ] || { echo "Error: Steam not found at '$STEAM_EXE'. Run: bash install.sh" >&2; exit 1; }

# Wine + DXVK-macOS + MoltenVK performance environment
export WINEPREFIX="$PREFIX"
export WINEMSYNC=1
export WINEDEBUG="${WINEDEBUG:--all}"
export WINEDLLOVERRIDES="d3d11=n;d3d10core=n"

export DXVK_HUD="${DXVK_HUD:-fps}"
export DXVK_ASYNC=1
export DXVK_STATE_CACHE=1
export DXVK_STATE_CACHE_PATH="$PREFIX/dxvk-cache"
export DXVK_LOG_LEVEL="${DXVK_LOG_LEVEL:-none}"

export MVK_CONFIG_FULL_IMAGE_VIEW_SWIZZLE=1
export MVK_CONFIG_FAST_MATH_ENABLED=1
export MVK_CONFIG_PERFORMANCE_LOGGING_FRAME_COUNT=0

mkdir -p "$DXVK_STATE_CACHE_PATH"

# Cleanly terminate any stale processes inside THIS prefix only
if [ -x "$WINESERVER" ]; then
  "$WINESERVER" -k >/dev/null 2>&1 || true
  sleep 1
fi

case "$MODE" in
  steam)
    echo "==> Launching Steam inside Wine prefix: $PREFIX"
    export STEAM_DISABLE_CHROME_SANDBOX=1
    exec "$WINE" "$STEAM_EXE" -no-cef-sandbox "${EXTRA_ARGS[@]+"${EXTRA_ARGS[@]}"}"
    ;;
  offline)
    echo "==> Launching CS2 in SAFE OFFLINE MODE (-insecure, VAC disabled)..."
    exec "$WINE" "$STEAM_EXE" -applaunch 730 -insecure -novid -nojoy -high "${EXTRA_ARGS[@]+"${EXTRA_ARGS[@]}"}"
    ;;
  online)
    cat <<'EOF' >&2
=============================================================================
  WARNING: ONLINE MODE (VAC ACTIVE OVER WINE + DXVK)
  Running CS2 online through Wine/DXVK is UNSUPPORTED by Valve and may cause
  VAC authentication errors or permanent account bans. Do NOT use your main
  Steam account. You proceed strictly at your own risk.
=============================================================================
EOF
    exec "$WINE" "$STEAM_EXE" -applaunch 730 -novid -nojoy -high "${EXTRA_ARGS[@]+"${EXTRA_ARGS[@]}"}"
    ;;
esac
