# Dukou Local · 渡口本地版

This is an unofficial fork of [qzz0518/Dukou v0.1.21](https://github.com/qzz0518/Dukou/tree/v0.1.21), maintained by [Frank-66](https://github.com/Frank-66). Credit for the original project goes to [qzz0518](https://github.com/qzz0518). The [MIT license](LICENSE) and [third-party notices](THIRD-PARTY-NOTICES.md) are preserved.

[简体中文](README.md) · [Upstream documentation](https://github.com/qzz0518/Dukou/blob/v0.1.21/README_EN.md)

## Download

[Universal DMG](https://github.com/Frank-66/Dukou/releases/download/v0.1.21-local.1/Dukou-Local-0.1.21-local.1-universal.dmg) · [Release notes and SHA-256](https://github.com/Frank-66/Dukou/releases/tag/v0.1.21-local.1)

For macOS 14 or later on Apple silicon or Intel. Open the DMG, drag the app to Applications, eject the volume and launch the app from Applications. Look for its menu bar icon. This build is ad hoc signed and has not been notarized by Apple. macOS may block the first launch. Verify the source and checksum and see [Apple's guidance](https://support.apple.com/en-us/102445).

## Changes

- **Editable starting position.** The newest message is position 1. After interruption, keeping the suggested position includes the previous batches. Changing it starts a separate segment. For a range of 1,000 messages, changing the suggested start from 601 to 651 selects positions 651 through 1,000. This leaves a gap of 50 messages. WeChat file size limits still apply.
- **Export through the oldest readable message.** The app checks for a stable top of the list and handles a final batch shorter than 100. Verify the resulting boundaries and attachments in the original chat. The Mac may have only part of the history.

## Build and test

Run these commands from the repository root. Building requires the macOS SDK, a Swift 6 toolchain and access to SwiftPM dependencies.

```bash
bash Scripts/make-app.sh
bash Scripts/verify-local.sh
```

The build produces `dist/渡口本地版.app` for the host architecture. It uses ad hoc signing, a per-user inbox, separate preferences and the “Local Dukou Shelf” share extension. Upstream automatic updates are disabled. Both built-in share extensions resolve the account home at runtime. For the universal DMG build commands see [the build instructions](README.md#在本机构建).

The checks use synthetic data and do not operate WeChat. Actual exports use UI automation and depend on the WeChat version, layout and accessible history. Enable the local share extension, grant Accessibility if needed, and try a small range first. Press Esc to interrupt. Keep chat content, keys, local paths and raw logs out of public reports.
