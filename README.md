# CheckScan

Flutter Android app: scan a receipt QR, resolve it via CheckScanProviders, store the receipt locally, then show history and simple stats.

Providers live in [CheckScanProviders](https://github.com/chiririll/CheckScanProviders). The app depends on that repo's Flutter FFI plugin (`providers_native` → `libcheckscan.so`).

## Run

```
flutter pub get
flutter test
flutter run
```

`flutter run` downloads `libcheckscan.so` from the CheckScanProviders GitHub Release that matches the plugin version (tag `vX.Y.Z` in [pubspec.yaml](pubspec.yaml)).

Scan fetches items immediately when the provider API answers. If it returns 403/429/503 (or `Retry-After`), the native library pauses further calls to that host and keeps the local total. History → **Догрузить состав** retries receipts that still have no items.

Provider tokens are not baked into the native library. Set them in **Настройки**. The screen lists fields from the native settings contract.

## Export and restore receipts

In **Настройки**, use **Экспорт чеков** to save or share your receipt history as JSONL. To restore it on either phone, pick that file under **Импорт чеков из JSONL**. Import adds missing receipts without overwriting existing copies. If a line is invalid, nothing is imported.

JSONL contains receipt data, not a full app backup. It does not restore settings, merchant customizations, or the original QR codes. Imported receipts are read-only snapshots and cannot fetch missing items from the provider.

Android first. UI is Russian (`ru` only in v1).
