# CS2 on macOS — Wine + DXVK Launcher (Unofficial)

**Unofficial open-source setup and launch scripts for running Counter-Strike 2 on Apple Silicon Macs using Wine Staging, DXVK-macOS, and MoltenVK.**

```text
CS2 (DirectX 11) ──► DXVK-macOS (async) ──► Vulkan ──► MoltenVK ──► Apple Metal
```

> ### ⚠️ IMPORTANT DISCLAIMER — VAC / ACCOUNT BAN RISK & NO LIABILITY
>
> - **Unofficial project:** This repository is **not** affiliated with, endorsed by, or supported by Valve, Steam, Wine, DXVK, or Apple. *Counter-Strike* and *Steam* are trademarks of Valve Corporation, used strictly for identification.
> - **VAC & Ban Risk:** Running Counter-Strike 2 through Wine, DXVK-macOS (`d3d11` / `d3d10core` DLL overrides), and `DXVK_ASYNC=1` is **unsupported by Valve**. Connecting to VAC-protected online servers through unofficial compatibility layers or overridden DirectX DLLs may cause VAC authentication failures, disconnects, or **permanent VAC / account bans**.
> - **Safe Default:** `launch.sh` launches in **offline practice mode (`-insecure`, VAC disabled) by default**. Online mode requires explicitly passing `--online`. If you ever choose to test online, **do not use your primary Steam account**.
> - **No Warranty / Zero Liability:** This software is provided strictly **"AS IS"** under the MIT License for educational and experimental use. **You use it entirely at your own risk.** The author accepts **zero responsibility** for VAC bans, account restrictions, hardware wear, or data loss.

---

## What Is Included (and What Is Not)

- **Included (MIT):** Clean, auditable shell scripts (`install.sh`, `launch.sh`, `make-app.sh`) and an optional generic FPS config (`configs/autoexec.cfg`).
- **Not Included:** Zero game files, zero Valve/Steam binaries, zero DXVK `.dll` binaries, zero Apple GPTK/D3DMetal files, and zero credentials.
  - `install.sh` downloads components directly from their official upstream sources (`wine@staging` via Homebrew, `Gcenx/DXVK-macOS` from GitHub Releases, and `SteamSetup.exe` from Valve's official CDN).
  - You sign into your own Steam account and download Counter-Strike 2 yourself.

## Requirements

- **Mac:** Apple Silicon (M1 / M2 / M3 / M4 / M5)
- **macOS:** macOS 14 (Sonoma) or macOS 15 (Sequoia) or newer
- **Memory & Disk:** 16 GB+ RAM (32 GB recommended), 80+ GB free disk space
- **Tools:** [Rosetta 2](https://support.apple.com/en-us/102527) and [Homebrew](https://brew.sh)
- **Account:** A Steam account with access to Counter-Strike 2 (App ID `730`)

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/Volkanyalc/cs2-on-macos-wine.git
cd cs2-on-macos-wine
```

### 2. Install Wine Staging, DXVK-macOS, and Steam

```bash
bash install.sh
```

By default, the Wine prefix is created at `~/CS2MacLauncher/wine-prefix` (override with `WINEPREFIX=/your/path bash install.sh`).

### 3. Download Counter-Strike 2 via Steam

Launch Steam inside the prefix:

```bash
bash launch.sh --steam-only
```

Sign in to Steam and install **Counter-Strike 2** (App ID `730`).

### 4. Launch CS2 (Safe Offline Mode by Default)

```bash
bash launch.sh
```

This starts CS2 with `-insecure` (VAC disabled) so you can safely benchmark FPS and test offline with bots.

### 5. Optional: Clickable macOS App Shortcut

```bash
bash make-app.sh
```

Creates `~/Applications/CS2 Offline (Wine).app` pointing to `launch.sh --offline`.

### Online Mode (Opt-In — At Your Own Risk)

> **Warning:** Online mode omits `-insecure` (VAC active). See the disclaimer at the top before ever using this flag, and do not risk your main Steam account.

```bash
bash launch.sh --online
```

## Optional FPS & Performance Tuning

- **Performance autoexec:** Copy `configs/autoexec.cfg` into your CS2 `game/csgo/cfg/` directory inside the Wine prefix, then launch with `+exec autoexec.cfg`:
  ```bash
  bash launch.sh -- +exec autoexec.cfg
  ```
- **FPS Overlay:** Enabled by default (`DXVK_HUD=fps`). Disable it with:
  ```bash
  DXVK_HUD=none bash launch.sh
  ```
- **Resolution:** Lowering in-game resolution (e.g., `1280x720` or `1600x900`) and disabling high-DPI Retina scaling significantly improves frame pacing on Apple Silicon.

## Rosetta 2 & Future macOS Compatibility

Wine relies on Apple's **Rosetta 2** to translate Windows `x86_64` binaries (Steam and CS2) on Apple Silicon.
- Works on current macOS releases with Rosetta 2 installed.
- Apple has announced long-term deprecation plans for Rosetta 2 in future macOS versions (with narrow game exceptions). If future macOS versions drop coverage for this pipeline, the translation layer will need to move to community emulators such as **FEX-Emu** or **box64**.

## Troubleshooting

- **Steam window fails to render (`steamwebhelper` crash):** Try `bash launch.sh --steam-only` (passes `-no-cef-sandbox -no-browser`) or reset the prefix processes with:
  ```bash
  WINEPREFIX="$HOME/CS2MacLauncher/wine-prefix" "/Applications/Wine Staging.app/Contents/Resources/wine/bin/wineserver" -k
  ```
- **Black screen or stutter on first launch:** DXVK compiles shaders as you play (`DXVK_STATE_CACHE=1` caches them inside the prefix so subsequent matches are smoother).
- **Clean Uninstall:**
  1. Remove the Wine prefix directory (`~/CS2MacLauncher/wine-prefix`) and any shortcut in `~/Applications/`.
  2. Uninstall Wine Staging if no longer needed: `brew uninstall --cask wine@staging`.

## Privacy & Security

- Pure, readable Bash scripts — zero obfuscated binaries, zero `sudo`, zero telemetry, zero credential collection.
- Downloads only over HTTPS (`curl -fsSL`) from official upstream URLs into an auto-cleaned temporary directory.
- Uses prefix-scoped `wineserver -k` instead of killing unrelated system processes.

## Project Files

| File | Purpose |
|---|---|
| `install.sh` | Checks Rosetta 2, installs `wine@staging`, initializes a 64-bit prefix, installs `DXVK-macOS`, and fetches the official Steam installer |
| `launch.sh` | Launches CS2 in safe offline mode (`-insecure`) by default, with opt-in `--online` and `--steam-only` modes |
| `make-app.sh` | Generates a clickable `.app` launcher bundle in `~/Applications/` |
| `configs/autoexec.cfg` | Optional generic CS2 performance configuration for Wine/DXVK |

## Author

Built by **Volkan Yalçın** — founder & solo developer of [ClarityBriefs](https://claritybriefs.com).
Connect on [LinkedIn](https://www.linkedin.com/in/volkan-yalcin/).

## License

MIT — see [`LICENSE`](LICENSE). Third-party software downloaded at install time (Wine, DXVK-macOS, MoltenVK, Steam) remains subject to its own respective licenses.
