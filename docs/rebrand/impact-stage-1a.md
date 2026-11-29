# Stage 1a — Impact report (Turn A, analysis only)

**Turn:** A only (no code yet)  
**Date:** 29 Nov 2026  
**Analyzed from:** `rebrand/integration` @ `08701df6e63c7c0cbd0c2007b6a29564677d81cd`  
**Prerequisite:** Stage 0c merged (#11) — confirmed.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** nic nie widać — dokładamy tylko pliki tokenów/fontów; żaden ekran ich jeszcze nie używa (goldeny mają zostać identyczne).
2. **Ryzyko:** **NISKIE** (nowe pliki + rejestracja licencji/fontów; bez logiki biznesowej, API, auth).
3. **Co mogłoby się zepsuć:** przypadkowe podpięcie nowych fontów do Theme / login; rozrost `pubspec` poza fonts/assets; brak `google_fonts` w repo vs wymóg `allowRuntimeFetching = false`.
4. **Zapobieganie:** tylko ALLOWED LIST; nic nie importuje `brand_*` poza nowymi testami; DMSans / NotoSans / ThemeData bez zmian; goldeny bez update.
5. **Decyzje Kingi (2026-11-29):**
   1. **1A** — DMSans bez zmian + dodatkowo bundle nieużywanych Poppins + Inter.
   2. **2B** — bez pakietu `google_fonts` (i tak nikt nie fetchuje).
   3. Newsreader jako **variable** `[opsz,wght]` (najwierniej §5 optical 6..72) + Hanken variable `[wght]`.
   4. Branch: **`rebrand/stage-1a`** — GO.

---

## 1) Git gate

- `git fetch --all --prune`: OK
- Working tree: **czyste** (`git status --porcelain` puste)
- Stage 0c: **domknięte** — `origin/rebrand/integration` tip = merge PR #11

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `08701df6e63c7c0cbd0c2007b6a29564677d81cd` | 2026-11-29 16:28:32 +0100 | Stage 0c: inventory, finance baseline, fonts config and screenshot script. (#11) |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 from …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:
- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Backend: Stage 1a **nie** rusza backendu. Railway auto-deploy: nie dotyczy tego stage’u (brak PR backend).

---

## 2) ALLOWED LIST (Turn B)

Tylko te ścieżki wolno tworzyć/zmieniać:

| Path | Action |
|---|---|
| `lib/theme/brand_tokens.dart` | **new** |
| `lib/theme/brand_text.dart` | **new** |
| `assets/fonts/**` | **new** font TTF (Newsreader, Hanken Grotesk; + Poppins/Inter jeśli Kinga potwierdzi w pyt. 1) |
| `pubspec.yaml` | **fonts/assets only** (sekcje `flutter: assets` / `flutter: fonts`) — patrz pyt. 2 o `google_fonts` dependency |
| `lib/main.dart` | **tylko** rejestracja OFL w `LicenseRegistry` + config `GoogleFonts` (jeśli dozwolone) |
| `test/theme/**` | **new** unit testy tokenów / kontrastu / diacritics |

**Poza listą = violation.** W szczególności **nie** edytujemy w 1a:
- `lib/theme/app_theme.dart`, `lib/theme/app_tokens.dart`
- `lib/screens/auth/role_selection_screen.dart` (login)
- `test/flutter_test_config.dart` (Stage 0c)
- `web/**`, `netlify.toml`, `scripts/netlify-build.sh`
- backend

Impact report (ten plik) jest artefaktem Turn A; w Turn B może wejść aktualizacja raw summaries — jeśli trzeba go commituje na stage branch (pytanie: czy dodać `docs/rebrand/impact-stage-1a.md` do ALLOWED LIST na Turn B? **Tak — proponuję**, bo raport i baseline muszą wylądować w PR; proszę o GO z tą rozszerzoną listą albo osobno).

---

## 3) Symbole do dodania / zmiany + usage map (LIVE)

### Nowe (jeszcze nie istnieją — usage = 0 wszędzie)

Planowane API (nazwy robocze; finalnie w Turn B zgodne z guidelines):

| Symbol | Plik | Usages dziś (`lib/` / `test/` / `integration_test/` / backend) |
|---|---|---|
| `BrandTokens` / kolory (`bg`, `paper`, `creamLight`, `cream`, `olive`, `ink`, `muted`, `hair`, `action`, `acqua`, `parentA`, `parentASoft`, `parentB`, `parentBSoft`, `solace`, `solaceSoft`, `warn`, `rejectSoft`, `gold`, `plus`, `onColor`, header tints) | `brand_tokens.dart` | **0** — nic nie importuje |
| Spacing (`s2`…`s48`), `radius` (=0), line widths, `tap` (=44) | `brand_tokens.dart` | **0** |
| `BrandText` styles: `displayXl` … `tab` (+ tabular nums dla amounts) | `brand_text.dart` | **0** |

**Świadomie nie ruszamy (LIVE, inventory):**
- `AppTheme` / `AppTokens` / `AppRadius` / `AppSpace` / `AppTints` — dalej służą UI; migracja w późniejszych stage’ach.
- `_loginPoppins` / `_loginInter` w `lib/screens/auth/role_selection_screen.dart` (**LIVE**) — obie funkcje mapują na `'DMSans'`; **0 zmian w 1a**.

### `lib/main.dart` (LIVE)

| Symbol | Zmiana w 1a | Usages |
|---|---|---|
| `main()` | dodanie wywołań `LicenseRegistry.addLicense(...)` oraz (opcjonalnie) `GoogleFonts.config.allowRuntimeFetching = false` tuż po `WidgetsFlutterBinding.ensureInitialized()` | entrypoint app; **jedyny** call site |
| Brak zmian: `CoparentesApp`, `_AppGate`, providery, routing | — | bez zmian |

### `pubspec.yaml`

| Sekcja | Zmiana |
|---|---|
| `flutter.fonts` | dopisanie rodzin Newsreader, HankenGrotesk (+ Poppins/Inter jeśli GO na pyt. 1); **bez** usuwania DMSans / NotoSans |
| `flutter.assets` | ewentualne ścieżki nowych TTF jeśli nie tylko pod `fonts:` |
| `dependencies` | **poza** „fonts/assets only” — wymaga odpowiedzi na pyt. 2 |

### Fonty dziś (LIVE, inventory § Fonts)

- Bundled: `DMSans` (Regular/Medium/SemiBold), assets NotoSans Regular/Bold (PDF).
- Login: nazwy Poppins/Inter, runtime **DMSans**.
- `test/fonts/`: Poppins-Medium, Poppins-Bold; Inter **brak**.
- `google_fonts`: **brak** dependency i **brak** importów w całym repo (grep 0).

---

## 4) Web impact

- Praca tylko na `rebrand/stage-1a` → PR do `rebrand/integration`.
- **Nic nie trafia na `main`** w tym stage’u (zakaz push/merge/PR do `main`).
- Współdzielony kod: dodanie nieużywanych tokenów/fontów **nie zmienia** renderu web na branchu mobile, dopóki Theme/login nie są podpięte.
- Gdyby kiedyś merge rebrand → web: wtedy Newsreader/Hanken + większy bundle — **nie robimy tego w 1a**; jeśli Kinga chce świadomie bundle fontów pod przyszły web, to pytanie produktowe, nie zmiana teraz.
- Pytanie (nie robimy): czy web na `main` kiedykolwiek będzie potrzebował tych samych TTF przed pełnym rebrandem? → **poza zakresem 1a**.

---

## 5) Zależne taby / features (regresja?)

| Obszar | Wpływ 1a |
|---|---|
| Start | brak (tokeny nieużywane) |
| Czat | brak |
| Kalendarz | brak |
| Finanse | brak |
| Dokumenty/Eksport | brak (NotoSans PDF nietknięty) |
| Dziecko (child login) | brak |
| Ustawienia (appearance/colour scheme) | brak (`AppColorScheme` nietknięty) |
| login/registration/onboarding/recovery | brak (DMSans zostaje) |
| demo mode & demo seed | brak |
| offline sync | brak |
| E2E encryption | brak |
| push notifications | brak |
| English overlay | brak |
| analytics events | brak |

Jedyny realny wektor regresji wizualnej: **gdyby** Turn B przypadkiem zmienił `ThemeData.fontFamily` albo login helpers — tego **nie** ma na ALLOWED LIST.

---

## 6) Risk level

**LOW / NISKIE**

Uzasadnienie: nowe pliki + assets + unit testy; brak modeli/API/DB/auth/encryption/payments; „Nothing uses these yet”; goldeny bez update.  
Podbicie do MEDIUM tylko jeśli: dodajemy `google_fonts` i coś zacznie z niego korzystać, albo bundle złych plików fontów podpiętych do Theme — obu unikamy.

---

## 7) Testy — pokrycie i luki

### Istniejące (nie zmieniamy asercji w 1a poza ewentualnym brakiem wpływu)

- `test/rebrand_baseline/finance_baseline_test.dart` — baseline finansów (0c)
- `test/flutter_test_config.dart` — ładuje Poppins (test) + DMSans + NotoSans; **nie na ALLOWED LIST** — w 1a nie edytujemy; nowe fonty brandowe nie muszą być w test config, bo UI ich nie używa
- Goldeny Stage 0c: manifest w `test/goldens/`; PNG goldeny CI — **nie update** w 1a (muszą zostać identyczne)

### Luki do wypełnienia w Turn B (`test/theme/**`)

1. Każdy hex tokenu = guidelines §3.5 / §3.3 (header tints).
2. Kontrast udokumentowanych par ≥ wartości guidelines §4 (relative luminance).
3. `BrandText`: obecność stylów display-xl … tab; tabular figures na amount styles.
4. Smoke diacritics PL (ąęłńóśźż) na Newsreader + Hanken (layout/measure, nie golden ekranu).
5. OFL: smoke, że `LicenseRegistry` rejestruje licencje fontów (jeśli da się asynchronicznie w teście).

### Pre-existing failures (nie naprawiamy w 1a)

- `test/recovery_code_onboarding_test.dart` — `Expected: <2>`
- `test/services/cookie_consent_controller_test.dart` — `Expected: true`

---

## 8) Baseline (Turn A raw)

`flutter analyze`
```
502 issues found. (ran in 4.7s)
```

`flutter test`
```
00:09 +224 -2: Some tests failed.
```

Failing tests (pre-existing, same as Stage 0c baseline):
- `test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2`
- `test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner`

Backend `npm test`: **NOT RUN** — Stage 1a nie dotyka backendu.

## 8b) Turn B verification (po GO)

`flutter analyze`
```
502 issues found. (ran in 2.6s)
```
(0 nowych issue względem Turn A)

`flutter test`
```
00:12 +252 -2: Some tests failed.
```
(+28 = nowe testy `test/theme/**`; te same 2 pre-existing failures)

`flutter test test/theme/`
```
00:00 +28: All tests passed!
```

Goldens `update-goldens`: **NOT RUN** — Stage 1a nie zmienia UI; goldeny mają zostać identyczne.

Screenshots iOS BEFORE/AFTER (`integration_test/screenshots_test.dart`): **NOT RUN** — brak widocznej zmiany ekranów w 1a (tokeny nieużywane); porównanie wizualne nie wnosi sygnału. Symulator nie był odpalany w tej turze.

Tag rollback: `pre-stage-1a` → `08701df6e63c7c0cbd0c2007b6a29564677d81cd` (`origin/rebrand/integration` tip przed stage).

---

## 9) Plan Turn B (po GO) — skrót

1. Branch `rebrand/stage-1a` from `rebrand/integration`.
2. Tag `pre-stage-1a` on current integration head (przed merge, wg protokołu).
3. Dodać `brand_tokens.dart` / `brand_text.dart` + TTF + pubspec fonts + `main.dart` license/config.
4. Unit testy w `test/theme/`.
5. `flutter analyze` / `flutter test` — 0 nowych faili; **bez** `update-goldens`.
6. Screenshots BEFORE/AFTER: oczekiwane **identyczne** (brak widocznej zmiany); jeśli skrypt 0c nie był odpalany lokalnie — NOT RUN z powodem albo CI.
7. PR → `rebrand/integration` (template D); merge dopiero po `MERGE OK`.

---

## 10) Open questions (poza numerowanymi dla Kingi)

- Czy `docs/rebrand/impact-stage-1a.md` wolno commitować w Turn B (rozszerzenie ALLOWED LIST o ten plik)?
- Źródło TTF: oficjalne Google Fonts download (OFL) — potwierdzenie, że wolno wrzucić binarne fonty do repo (rozmiar bundle).
)
