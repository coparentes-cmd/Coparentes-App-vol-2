# A0 baseline — Android toolchain spike

**Data:** 2026-12-05 (baza wyrównana do Beta 3: 2026-12-06)  
**Worktree:** `~/development/Coparentes-App-android-spike`  
**Branch:** `mobile/android-spike` (no upstream)  
**HEAD:** matching `origin/rebrand/integration` (= TestFlight **1.1.0+3** / Beta 3, PR #55)  
**Stan:** Apple (TF build 3) i Android spike na wspólnej bazie integration.

---

## Gate iOS

- **(b) Waiver przez GO A0:** Kinga napisała `GO A0` po planie SAFETY v3.2 (2026-12-05).  
  Treść: zezwolenie na start spike Androida przed pełnym PASS smoke iOS TF `1.1.0 (2)`. Spike nie rusza `ios/**`.  
- Smoke iPhone TF: **nie** oznaczony tu jako PASS (Waiting for Review / brak raportu PASS w tej sesji).

---

## SYNC / ancestry

| Ref | Hash | Data |
|-----|------|------|
| `origin/rebrand/integration` | `f8372e2…` | 2026-12-04 |
| `origin/main` | `104250b…` | 2026-11-22 |
| `origin/mobile/main` | `452a329…` | 2026-12-02 |

- `origin/main` **jest** przodkiem `origin/rebrand/integration` → OK.  
- `origin/mobile/main` **nie** jest formalnym przodkiem (merge commit `452a329` poza linią integration).  
  **Ocena:** oba parenty merge są w integration; integration ma **+52** commitów względem `mobile/main`. Brak unikalnej treści „do zaciągnięcia” z `mobile/main` → spike kontynuowany z notatką (nie pełny STOP SYNC).

Lokalny tip Kingi (`Coparentes-App-chat-whatsapp`) jest **ahead 3** + brudne `ios/**`/`lib/**` — **nietknięty**. Spike = osobny worktree.

---

## Worktree verify

```
git status → clean (+ untracked docs/android-spike/ tylko dokumenty)
HEAD == origin/rebrand/integration
@{u} → fatal: no upstream configured  (OK, --no-track)
flutter pub get --enforce-lockfile → OK, status clean (bez zmiany lockfile)
```

---

## flutter doctor (skrót)

```
[✓] Flutter (Channel stable, 3.47.9)
[✗] Android toolchain - Unable to locate Android SDK
[✓] Xcode 27.2
[✓] Chrome
[✓] Connected device (iOS sim + iPhone wireless + macOS + Chrome)
[✓] Network resources
! Doctor found issues in 1 category.
```

Pełny log: sesja `/tmp/a0-doctor.log` (nie commitowany).

---

## flutter devices

**Brak urządzenia / emulatora Android.**  
Widoczne: Coparentes F1 iPhone (sim), iPhone Kinga (wireless), macOS, Chrome.  
`flutter emulators` → Unable to find any emulator sources (brak AVD / SDK).

---

## flutter analyze

```
258 issues found. (ran in 4.5s)
```

- `error •` count: **0** (infos/warnings; pre-existing).  
- Nie naprawiano w A0.

---

## flutter test

| Suite | Wynik |
|-------|--------|
| `test/web_push_isolation_test.dart` | **All tests passed** (+3) |
| `flutter test` (pełne) | **+524 -1** Some tests failed |

**Pre-existing failure (nie naprawiane):**  
`test/recovery_code_onboarding_test.dart` — `registerWorkspace: no client E2E setup, tour starts at step 2`  
Expected: `<2>`, Actual: `<null>`.

---

## Wynik A0

| Kryterium | Status |
|-----------|--------|
| Gate iOS (PASS lub waiver) | PASS (waiver via GO A0) |
| Clean worktree spike | PASS |
| Branch / no upstream | PASS |
| Baseline analyze/test | PASS (z 1 znanym fail testu) |
| Android device/SDK | **FAIL — STOP** |

### STOP A0 → A1

**Nie można wejść w A1**, dopóki Kinga nie zainstaluje Android SDK / Android Studio i nie pojawi się urządzenie w `flutter devices`.

**Co zrobić (Kinga):**
1. Zainstaluj [Android Studio](https://developer.android.com/studio).  
2. First launch → zainstaluj Android SDK + akceptuj licencje.  
3. Device Manager → utwórz AVD (np. Pixel, API 34).  
4. Uruchom emulator.  
5. W worktree: `flutter doctor` (Android toolchain zielony) + `flutter devices` pokazuje android.  
6. Napisz **`GO A0 resume`** albo **`GO A1`**.

Cursor **nie** instaluje Android Studio za Ciebie.

---

## Pliki w worktree (tylko docs)

- `docs/android-spike/PLAN-v3.md` (kopia planu)  
- `docs/android-spike/A0-baseline.md` (ten plik)  

Tip Kingi `Coparentes-App-chat-whatsapp` — bez zmian w tej fazie poza wcześniejszym PLAN w jej katalogu (już istniał).
