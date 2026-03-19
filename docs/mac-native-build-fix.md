# macOS Native Binding Build Fix

This project uses several native Node.js binaries during local build/runtime on macOS, including:

- `@next/swc-darwin-arm64`
- `lightningcss-darwin-arm64`
- `@tailwindcss/oxide-darwin-arm64`

If `node_modules` was copied, restored, synced from another location, or downloaded in a way that preserved macOS quarantine metadata, local builds may fail even though Vercel builds succeed.

## Typical Symptoms

- `npm run build` fails locally but Vercel production deploy succeeds
- Errors mention any of the following:
  - `library load disallowed by system policy`
  - `code signature ... not valid for use in process`
  - `Cannot find native binding`
  - `Cannot find module '../lightningcss.darwin-arm64.node'`
  - `Cannot find module './tailwindcss-oxide.darwin-arm64.node'`

## Root Cause

macOS Gatekeeper may attach `com.apple.quarantine` to native `.node` binaries inside `node_modules`. When Node.js tries to load them, the OS blocks the library load.

## One-Command Fix

```bash
npm run fix:mac-native
```

Expected output:

```bash
fix:mac-native scanned=<count> cleared=<count>
```

## Recommended Local Recovery Flow

```bash
npm run fix:mac-native
npm run build
npm run start
```

Notes:

- `npm run build` now auto-runs `npm run fix:mac-native` first via `prebuild`
- `npm run start` also runs the same fix script before starting the standalone server
- `npm run deploy:vercel` runs the local production build first, so the same fix is part of the local deploy flow too
- `npm run healthcheck` now supports `PORT` / `HEALTHCHECK_URL` overrides and runs the fix script before restart attempts
- Ready-to-copy PORT 3001 LaunchAgent / cron examples live under `docs/examples/`
- On non-macOS systems, the fix script exits safely with a skip message

## Manual Verification

Check whether a binary still has quarantine metadata:

```bash
xattr -l node_modules/@next/swc-darwin-arm64/next-swc.darwin-arm64.node
```

If you still see `com.apple.quarantine`, run the fix script again.

---

# macOS 本機 Native Binding 修復 SOP

本專案在 macOS 本機 build / runtime 時會使用多個原生 Node.js binary，例如：

- `@next/swc-darwin-arm64`
- `lightningcss-darwin-arm64`
- `@tailwindcss/oxide-darwin-arm64`

如果 `node_modules` 是從其他位置複製、同步、還原，或者經某些下載方式保留了 macOS quarantine metadata，就可能出現：**本機 build 失敗，但 Vercel 遠端 deploy 正常**。

## 常見症狀

- `npm run build` 只在本機失敗
- 錯誤訊息包含：
  - `library load disallowed by system policy`
  - `code signature ... not valid for use in process`
  - `Cannot find native binding`
  - `Cannot find module '../lightningcss.darwin-arm64.node'`
  - `Cannot find module './tailwindcss-oxide.darwin-arm64.node'`

## 根因

macOS Gatekeeper 會對 `node_modules` 內的 native `.node` 檔案附加 `com.apple.quarantine`。Node.js 載入時會被系統阻擋，所以看起來像套件壞掉，但其實是系統層封鎖。

## 一鍵修復

```bash
npm run fix:mac-native
```

預期輸出：

```bash
fix:mac-native scanned=<count> cleared=<count>
```

## 建議本機修復流程

```bash
npm run fix:mac-native
npm run build
npm run start
```

補充：

- `npm run build` 現在會透過 `prebuild` 自動先跑 `npm run fix:mac-native`
- `npm run start` 也會在起 standalone server 前先跑修復腳本
- `npm run deploy:vercel` 會先做本機 production build，所以 deploy flow 也自動帶上這個修復
- `npm run healthcheck` 現在支援 `PORT` / `HEALTHCHECK_URL` override，並且會在重啟前先跑修復腳本
- `docs/examples/` 已加入可直接複製的 PORT 3001 LaunchAgent / cron 範例
- 非 macOS 環境會自動略過，不會影響 Linux / Vercel

## 手動驗證

可用以下指令確認某個 native binary 是否仍帶 quarantine：

```bash
xattr -l node_modules/@next/swc-darwin-arm64/next-swc.darwin-arm64.node
```

如果仍見到 `com.apple.quarantine`，再執行一次 fix script 即可。
