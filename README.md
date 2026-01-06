# 🧪 Formula Legends – Steam Deck / Linux Mods Cooker

A small **Steam Deck-friendly** script to run the Windows mod cooker via **Proton** so you can **cook textures/assets** for mods.

✅ Script:

- `CustomConfigurationConverter_Linux_fixed.sh`

## 🤔 Why a “fixed” script?

Formula Legends added an **official script** in **patch 1.2**, but on Steam Deck/Linux it may *run* without actually processing files because it:

- sets a fictional `SteamAppId` (`99999999`) instead of Formula Legends
- does not point Proton/cooker to the correct Mods path

Result: the cooker starts, but it **doesn’t process any mod files**.

## ✅ What this fix does

- 🎯 sets the correct `SteamAppId` for Formula Legends (`3194360`)
- 🗂️ fixes the Mods path so the cooker can see and process all files (via a local `ModsLink` symlink)

## 🚀 Usage

1. Put the script inside the game `Mods/` folder.
2. Run it (Steam Deck Desktop Mode recommended).

## 🔗 Reference

- Patch notes (manual reading): https://steamdb.info/patchnotes/21226311/

SteamDB may require a browser (it can block automated access with CAPTCHA/403).
