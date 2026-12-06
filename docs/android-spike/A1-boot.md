# A1 — Boot (debug + spike_flutter)

**Data:** 2026-12-06  
**Worktree:** `~/development/Coparentes-App-android-spike`  
**HEAD:** `09d030e` + lokalna zmiana `android/build.gradle.kts` (GO A1-compileSdk)  
**Wersja:** `1.1.0+3`  
**Device:** `emulator-5554` (sdk gphone64 arm64, API 37)

---

## Wrapper

- `spike_flutter` w sesji shell; `DEFINE_SPIKE` z literal `spike-offline.invalid`.  
- `spike_flutter pub get --enforce-lockfile` → OK.

---

## Kroki

| Krok | Wynik |
|------|--------|
| `rm` starego APK | OK |
| `spike_flutter build apk --debug` | **PASS** (po GO compileSdk) |
| `spike_flutter run -d emulator-5554` | **PASS** — `Flutter run key commands` |
| UI start / Backend niedostępny | **PASS** (Kinga) |
| Tryb demo → Start | **PASS** (Kinga, 2026-12-06) |
| `git diff` | tylko `android/build.gradle.kts` + docs |

## Wynik A1

**PASS** — boot debug + demo na emulatorze OK.

---

## Fix compileSdk (GO A1-compileSdk)

`file_picker` hardcoduje `compileSdk 34`; `flutter_plugin_android_lifecycle` wymaga 36+.  
AGP 9 finalizuje DSL wcześnie → w `android/build.gradle.kts` użyto `finalizeDsl { compileSdk = 36 }` dla `com.android.library`.  
Usunięto też `evaluationDependsOn(":app")` (blokowało poprawny hook).

---

## APK

- Path: `build/app/outputs/flutter-apk/app-debug.apk` (~168 MB)  
- SHA-256: `7e3ab8885eb9e125c8d028597925114c6732d8f183785bbacb2dfb8395e94e15`  
- **Nie dystrybuować** (debug, spike, offline API).

---

## Co Kinga klika na emulatorze (1 min)

1. Ekran logowania — może być „Backend niedostępny” / błąd sieci → **OK**.  
2. Wejdź w **Tryb demo** (rodzic).  
3. Czy widać Start bez czerwonego crasha?  
4. Napisz **`A1 PASS`** albo co widać / crash.

Potem: **`GO A3.1`** na smoke nawigacji.
