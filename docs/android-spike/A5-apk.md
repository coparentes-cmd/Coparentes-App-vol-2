# A5 — Lokalny debug APK (nie dystrybuować)

**Data:** 2026-12-06  
**Build:** wyłącznie `spike_flutter build apk --debug`  
(`COPARENTES_API_BASE_URL=https://spike-offline.invalid/api`)  
**Zakaz:** `--release` / `--profile` / e-mail / chmura / Play / App Distribution / testerzy.

---

## Artefakt

| Pole | Wartość |
|------|---------|
| Ścieżka | `build/app/outputs/flutter-apk/app-debug.apk` |
| Rozmiar | 215 776 883 B |
| SHA-256 | `3cf710414ec46bdd55b1b30b1518d72f8b962b5bdb400a673aaa4787bb6d390b` |
| Czas (UTC) | `2026-12-06T18:53:14Z` |

## Weryfikacja przed instalacją

```bash
unzip -p build/app/outputs/flutter-apk/app-debug.apk \
  assets/flutter_assets/kernel_blob.bin | grep -c spike-offline.invalid
```

**Wynik:** `1` (≥ 1 wymagane) → OK do instalacji.

W blobie widać też `https://getcoparentes.app` (public site / copy) oraz wzmiankę `railway.app` w kodzie środowiska — **API base** w tym APK to `https://spike-offline.invalid/api`.

## Instalacja (tylko emulator spike)

```bash
adb -s emulator-5554 shell pm clear app.getcoparentes.coparentes
adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-debug.apk
adb -s emulator-5554 shell pm clear app.getcoparentes.coparentes
```

**Wynik:** `Success` (clear → install -r → clear).

Ikona: domyślna Flutter — OK (nie dystrybuujemy).

---

## Wynik A5

**PASS** — świeży debug APK z `.invalid`, hash zapisany, instalacja tylko lokalnie na AVD, bez dystrybucji.
