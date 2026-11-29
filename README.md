# omf-ios-emoji

Modular Apple iOS Emoji extension for [Oh My Font](https://gitlab.com/nongthaihoang/oh_my_font).

## Contents

- `omf-extension/50_ios_emoji.sh` — Oh My Font extension script (installs `Emoji.ttf` once, symlinks existing system emoji targets, preserves `/data/fonts/config`, and disables GMS `FontsProvider` once without per-boot lag)
- `prebuilt/IosEmoji.ttf` — iOS 26.4 / Unicode 17.0 color emoji font (`CBDT`/`CBLC`)

## Installation

1. Download the latest [Oh My Font](https://gitlab.com/nongthaihoang/oh_my_font) module zip.
2. Create `/sdcard/OhMyFont/` (if it does not already exist).
3. Copy `omf-extension/50_ios_emoji.sh` and `prebuilt/IosEmoji.ttf` into `/sdcard/OhMyFont/`:
   ```sh
   /sdcard/OhMyFont/50_ios_emoji.sh
   /sdcard/OhMyFont/IosEmoji.ttf
   ```
   *(Optional)* In `/sdcard/OhMyFont/config.cfg`, you can explicitly set `EMOJI=true` (or `EMOJI=false` to disable the extension without deleting it).
4. Flash the Oh My Font zip in **Magisk** / **KernelSU** and reboot.

## Credits

- [Oh My Font](https://gitlab.com/nongthaihoang/oh_my_font) by Nong Thai Hoang (`nongthaihoang`) — font module framework and extension system
- [Keinta15/Magisk-iOS-Emoji](https://github.com/Keinta15/Magisk-iOS-Emoji) — Android-packaged iOS 26.4 emoji font (`IosEmoji.ttf`)
