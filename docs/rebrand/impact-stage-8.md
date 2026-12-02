# Stage 8 — Impact report (Turn A)

**Turn:** B — coded after GO stage 8 (1 Dec 2026)  
**Branch (po GO):** `rebrand/stage-8` from `origin/rebrand/integration` @ `66cee94d…`  
**Backend w tym PR:** **brak** (maile tylko lista; osobny PR po OK Kingi)  
**REVIEW GATE:** **NIE** (assets + prezentacja widgetów / PDF header)

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** nowa ikona iOS + splash (znak na muślinie `#F5EEE4`), loadery w brand teal, snackbar radius 0, PDF header (Hanken + brand); empty states **pominięte**; maile **później**.
2. **Ryzyko:** **NISKIE** (assets + prezentacja). Podbicie jeśli ujednolicenie `BrandTokens.bg` → `#F5EEE4` (cała app + goldeny) albo wyjątek `android/**` pod ikonę powiadomień.
3. **Co mogłoby się zepsuć:** launcher_icons z `android: true`; rozjazd `#F5EEE4` vs book `#FBF9F7`; na Androidzie kolorowa ikona notyfikacji = biały kwadrat.
4. **Zapobieganie:** iOS-only launcher config; splash ręcznie; PDF tylko header; zero `web/**`; Android notyfikacja tylko po Twoim TAK na wyjątek listy.
5. **Odpowiedzi Kingi (1 Dec 2026 ~18:48) + 2 doprecyzowania przed GO:**
   1. Podgląd ikony: **OK**
   2. Ikona/splash tło: **`#F5EEE4` (muślin)** — wybór z 29.11
   3. Loader: **brand teal `#115A51`**
   4. Splash: **ręcznie**, bez `flutter_native_splash`
   5. Rozszerzenie ALLOWED LIST: **TAK**, tylko wymienione pliki
   6. Empty states: **pominąć** (osobno)
   7. PDF: **Hanken** (bez Newsreader)
   8. Maile: **osobno, później**
   9. Ikona powiadomień: **TAK** (Android = monochrome)

   **Doprecyzowania (czekam):**
   1. **Token `bg` vs księga:** dziś `BrandTokens.bg` **i** księga v2.0 mają **`#FBF9F7`**. Czy ujednolicenie = zmienić **oba** na **`#F5EEE4`** (muślin z 29.11) i dopisać decyzję do §14? To wymaga dopisania do ALLOWED LIST: `lib/theme/brand_tokens.dart` + `docs/rebrand/coparentes-brand-guidelines.md` (§3 + §14). **A) tak, oba → `#F5EEE4`** / **B) nie ruszaj tokenu/księgi w 8 — tylko ikona/splash na muślinie**.
   2. **Android notification icon:** Stage 8 zabrania `android/**`, a monochrome ikona notyfikacji **musi** żyć w `android/app/src/main/res/…` (+ zwykle meta w `AndroidManifest.xml`). **A) wyjątek ALLOWED LIST** tylko na drawable monochrome + manifest meta (bez launcher icon / splash Android) **B) tylko przygotować asset w `assets/branding/` w tym stage; podpięcie Android później**.

---

### Decyzje zamknięte → ALLOWED LIST (po GO, z zastrzeżeniem doprecyzowań)

| Path | Scope |
|---|---|
| `ios/Runner/Assets.xcassets/**` | AppIcon + LaunchImage |
| `ios/Runner/Base.lproj/LaunchScreen.storyboard` | bg `#F5EEE4` + logo |
| `pubspec.yaml` | tylko `flutter_launcher_icons`: `android: false` |
| `assets/branding/coparentes-app-icon-1024.png` | source ikony |
| `lib/widgets/**` | snackbar/dialog chrome jeśli tu; **bez** empty states |
| `lib/theme/app_theme.dart` | `progressIndicatorTheme` = brand `#115A51` |
| `lib/utils/app_snackbar.dart` | radius 0 / brand |
| `lib/services/export_pdf_service.dart` | header/logo/Hanken/kolory brand |
| `test/export_pdf_service_test.dart` | asercje header |
| `test/goldens/**` (stage_8) | tylko jeśli potrzeba po theme/snackbar |
| `docs/rebrand/impact-stage-8.md` | ten raport |
| `docs/rebrand/screens/stage-8/**` | BEFORE/AFTER |

*(plus pliki z doprecyzowania 1–2 jeśli A)*

---

## 1) Git gate

- `git fetch --all --prune`: OK
- Working tree na starcie Turn A: **czyste**
- Current branch (workspace): `rebrand/stage-6b` (po merge 6b; Turn B utworzy świeży `rebrand/stage-8` z integration)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `66cee94d06f188842491602990a2b3ef5c8f2a06` | 2026-12-01 18:35:34 +0100 | Merge pull request #33 from …/rebrand/stage-6b |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 from …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:
- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Backend Stage 8 app PR: **nie ruszamy**.  
Railway: merge/push backend `main` = **auto-deploy** (`docs/rebrand/release-backend.md`) — dotyczy **tylko** ewentualnego późniejszego PR maili, nie tego Turn B.

Lokalny `rebrand/integration` (`3837f782…`) jest **za** `origin/rebrand/integration` — Turn B bazuje na **origin**.

---

## 2) App icon — preview (Turn A)

**Wymaganie:** pokazać Kingi podgląd **przed** generowaniem rozmiarów.

| Źródło | Stan |
|---|---|
| `assets/branding/coparentes-app-icon-1024.png` | Istnieje 1024×1024, ale tło **prawie czarne** `(12,12,14)` — **nie** spełnia Stage 8 (`#F5EEE4`) |
| `assets/branding/logo_znak.png` | 46×32 (UI tile) — za małe jako jedyne źródło hi-res |
| `docs/rebrand/assets/logo_znak.svg` / `assets/branding/logo_znak.svg` | Właściwy znak (teal / purple / coral) |

**Podgląd wygenerowany w Turn A** (SVG → PNG, znak wycentrowany ~70% szerokości, tło `#F5EEE4`): pokazany Kingi w czacie (plik roboczy poza repo: `/tmp/stage8-app-icon-preview-F5EEE4.png`).  
**Nie commitujemy** finalnych ikon przed odpowiedzią na pyt. 1–2.

Obecny `flutter_launcher_icons` w `pubspec.yaml`:

```yaml
flutter_launcher_icons:
  android: true   # ← trzeba zmienić na false w Stage 8
  ios: true
  image_path: assets/branding/coparentes-app-icon-1024.png
  remove_alpha_ios: true
```

`ios/Runner/Assets.xcassets/AppIcon.appiconset/` — pełny zestaw iPhone/iPad + marketing 1024; hash marketing ≠ source PNG (stary generat).

---

## 3) Native splash (iOS, light only)

| Element | Stan dziś |
|---|---|
| `ios/Runner/Base.lproj/LaunchScreen.storyboard` | białe tło (`red=1,green=1,blue=1`) + `LaunchImage` wycentrowany |
| `LaunchImage.imageset/LaunchImage*.png` | **1×1** placeholder |
| `flutter_native_splash` | **brak** w `pubspec` / brak pliku konfiguracyjnego |

**Plan (po odpowiedzi pyt. 4):**  
- **Bez nowego pakietu:** storyboard bg → `#F5EEE4` lub `#FBF9F7` (pyt. 2) + LaunchImage = znak logo.  
- **Z pakietem:** tylko po OK; konfiguracja **iOS only**, bez zapisu `android/` / `web/`.

---

## 4) Android / web — out of scope

- **Nie** ruszać `android/**`.
- **Nie** ruszać `web/**` (ikony, manifest, favicon) — WEB UNTOUCHABLE.
- Tooling: `android: false` w `flutter_launcher_icons`; nie dodawać ścieżek web do splash/icon.

---

## 5) ALLOWED LIST (Turn B) — propozycja

### 5a) Ze stage (core)

| Path | Scope |
|---|---|
| `ios/Runner/Assets.xcassets/**` | AppIcon wszystkie rozmiary + LaunchImage; **bez** innych katalogów poza Assets |
| `ios/Runner/Base.lproj/LaunchScreen.storyboard` | bg cream + logo; light only |
| `pubspec.yaml` | **tylko** istniejący blok `flutter_launcher_icons` (`android: false`); splash config **tylko jeśli** pyt. 4 = TAK |
| `lib/widgets/**` | EmptyState (text-only), loadery/snackbary/dialogi **w tych plikach**; bez logiki biznesowej |
| `lib/services/export_pdf_service.dart` | **tylko** header/logo/fonts/kolory brand; bez zmiany filtrów/sekcji/hash |
| `test/goldens/**` (stage_8) | Goldeny widgetów zmienionych w 8 (EmptyState / dialog chrome jeśli dotyczy); width 360/390/430 + textScale 1.3/2.0 |

### 5b) Prośba o rozszerzenie (pyt. 5)

| Path | Scope |
|---|---|
| `assets/branding/coparentes-app-icon-1024.png` | Nowy source: znak na tle z pyt. 2 |
| `lib/theme/app_theme.dart` | `progressIndicatorTheme` (olive/ink lub brand — pyt. 3); ewentualnie dopięcie refresh |
| `lib/utils/app_snackbar.dart` | radius **0** (dziś 10); domyślne kolory z theme / brand |
| `test/export_pdf_service_test.dart` | Asercje visual/header po zmianie PDF; lista w PR |
| `docs/rebrand/impact-stage-8.md` | Ten raport + raw summaries po Turn B |
| `docs/rebrand/screens/stage-8/**` | BEFORE/AFTER (ikonę/splash/PDF jeśli script nie złapie — osobne ujęcia OK) |

### 5c) Wykluczone

| Path | Powód |
|---|---|
| `web/**`, `netlify.toml`, `scripts/netlify-build.sh` | WEB UNTOUCHABLE |
| `android/**` | Stage: out of scope |
| `lib/features/**`, `lib/screens/**` (poza tym, czego nie ma na liście) | Empty/refresh często tu — tylko po TAK w pyt. 6 / rozszerzeniu |
| Backend `mailer.js` | Osobny PR po pyt. 8 |
| Modele / API / auth / E2E / payments | Poza stage |

---

## 6) Symbole / użycia (LIVE)

### 6a) Ikona / splash tooling

| Symbol / config | Użycia |
|---|---|
| `flutter_launcher_icons` (`pubspec.yaml`) | Dev-dependency + config; komentarz „dart run flutter_launcher_icons”; zapisuje `ios/Runner/Assets.xcassets/AppIcon.appiconset/**` (i dziś android jeśli true) |
| `LaunchScreen.storyboard` / `LaunchImage` | Tylko native iOS cold start |

### 6b) `EmptyState` (`lib/widgets/common_widgets.dart`)

| Symbol | Użycia w `lib/`, `test/`, `integration_test/` |
|---|---|
| `EmptyState` | **Tylko definicja** w `common_widgets.dart` — **0 call sites**. Martwy względem ekranów. |

Puste stany LIVE = inline stringi (`Brak wydatków`, `Brak wiadomości`, …) w feature/screens — **poza** domyślną ALLOWED LIST.

### 6c) Loadery / refresh

| Symbol | Stan |
|---|---|
| `CircularProgressIndicator` | ~46 wystąpień w `lib/` — większość **bez** `color` (theme default); część `Colors.white` na przyciskach |
| `progressIndicatorTheme` | **brak** w `app_theme.dart` |
| `RefreshIndicator` | LIVE: `documents_screen.dart`, `messaging_screen.dart` (×2) — **bez** `color:`; poza `lib/widgets/**` |
| `BrandTokens.olive` | Alias → `ink` `#1D1B17` (`brand_tokens.dart`) |

### 6d) Snackbar / dialog

| Symbol | Stan |
|---|---|
| `SnackBarThemeData` w `app_theme.dart` | Już `backgroundColor: BrandTokens.olive`, radius 0, floating |
| `showTopSnackBar` (`lib/utils/app_snackbar.dart`) | Nadpisuje `shape` → `BorderRadius.circular(10)` — **rozjazd z brand radius 0** |
| `DialogThemeData` w `app_theme.dart` | paper + radius 0 + hairline — już blisko brand |
| `AlertDialog` | Dużo call sites w features/settings — poza listą; theme globalny złapie tło/kształt |

### 6e) PDF (`lib/services/export_pdf_service.dart`) — LIVE

| Element dziś | Plan Stage 8 (header only) |
|---|---|
| Nagłówek tekst `'Coparentes'` | + logo znak (recolour / embed PNG/SVG→PNG) |
| Kolor tytułu `PdfColors.blue800` | Brand teal `#115A51` (PdfColor) |
| Fonty | Już **Hanken** Regular/Bold (Stage 5f); Newsreader — pyt. 7 |
| Test | `test/export_pdf_service_test.dart` (m.in. diacritics / Hanken) |

### 6f) Brand logo widgets (kontekst, niekoniecznie edycja)

| Symbol | Path | Uwaga |
|---|---|---|
| `BrandLogo` / `BrandLogo.logoZnakAsset` | `lib/widgets/brand_widgets.dart` | LIVE; PDF może reuse asset path, bez zmiany API widgetu jeśli nie trzeba |

---

## 7) Email templates (backend) — lista Turn A

Źródło: `/Users/kingastaszewska/Desktop/coparentes-backend-main/src/utils/mailer.js`  
HTML dziś: Arial + akcent **`#00C896`** (stary mint) — nie Teal v2.

| Funkcja | Subject (skrót) | Uwagi |
|---|---|---|
| `sendInviteEmail` | Zaproszenie do Coparentes | soft-fail; link + opcjonalny kod |
| `sendOtpEmail` | Twój kod weryfikacyjny – Coparentes | TTL z env |
| `sendPasswordResetLinkEmail` | Reset hasła – Coparentes / + konto dziecka | parent lub child |
| `sendRecoveryCodeEmail` | Kod odzyskiwania czatu – Coparentes / + dziecko | E2E recovery |
| `sendWeeklyStatsEmail` | Coparentes — tygodniowe statystyki kont (…) | ops; bez PII |
| `sendTempPasswordEmail` | Jednorazowe hasło – Coparentes | **legacy / smoke tests**; auth reset już na link |

**Zmiany maili:** tylko po OK Kingi (pyt. 8), **osobny PR backend**, additive HTML/CSS; merge backend `main` = **deploy Railway**.

---

## 8) Store screenshots / listing — out of scope (checklist na później)

Do aktualizacji **poza** Stage 8 (App Store Connect / Stage 9):

1. **App icon** 1024 (marketing) — po tym stage będzie nowa; Connect musi dostać ten sam asset.
2. **Screenshots** iPhone (6.7" / 6.5" / 5.5" itd.) — UI rebrand (Start, Czat, Kalendarz, Finanse, Ustawienia, panel dziecka).
3. **Nazwa / subtitle / promotional text** — jeśli nadal stare „olive/mint” copy.
4. **Description** + keywords — po copy brand Teal.
5. **Preview video** (jeśli jest) — out of date po rebrandzie.
6. **Privacy policy / support URL** — tylko jeśli się zmieniają (nie w 8).
7. **TestFlight** whatsnew — przy buildzie ze Stage 9.

---

## 9) Web impact

- PR target: **`rebrand/integration` only** — **nie** `main`.
- Netlify buduje z `main` → **bez zmian** ikon/favicon/web splash.
- Współdzielony Flutter (`lib/widgets`, `export_pdf_service`): na branchu rebrand web **demo/local** zobaczy PDF/empty/loader changes; produkcja web **nie**, dopóki ktoś nie zmerguje rebrand → main (czego **nie** robimy w tym planie).
- Pytanie (nie robimy w 8): czy kiedyś osobny stage web ma dostać te same favicon/PWA ikony?

---

## 10) Dependent tabs / features

| Obszar | Impact Stage 8 |
|---|---|
| Start / Czat / Kalendarz / Finanse / Dokumenty | Splash/ikonа przy starcie app; PDF header przy eksporcie; refresh/loader kolory jeśli theme |
| Eksport | PDF header/fonts/kolory |
| Dziecko | Splash/icon; empty jeśli kiedyś użyje `EmptyState` |
| Ustawienia / appearance | Dialog/snackbar theme; colour scheme **nie** ruszamy (C7) |
| Login / register / onboarding / recovery | Splash przed first frame; snackbary przez theme/`showTopSnackBar` |
| Demo / seed | Bez zmian logiki |
| Offline / E2E / push | Bez zmian; notification icon = app icon (pyt. 9) |
| English overlay | Tylko jeśli nowe stringi w empty — dziś mało prawdopodobne |
| Analytics | **Bez** nowych event names |

---

## 11) Risk

**LOW** — assets iOS + prezentacja.  
Podbicie do MEDIUM tylko jeśli: dodamy `flutter_native_splash` bez whitelisty platform, albo ruszamy mailer/backend w tym samym PR, albo zmieniamy więcej niż header PDF.

---

## 12) Tests — pokrycie i luki

| Area | Istniejące | Luka Stage 8 |
|---|---|---|
| PDF | `test/export_pdf_service_test.dart` | Asercja kolorów/header/logo po zmianie |
| Theme widgets | `test/goldens/stage_1b_theme_widgets_test.dart` | Ewentualnie stage_8 empty/dialog |
| Logo | `test/goldens/stage_1c_brand_logo_test.dart` | Nie ruszać goldens 1c bez potrzeby |
| iOS assets | brak unit | Smoke: build iOS / wizualnie Home Screen + cold start |
| Snackbar helper | brak dedykowanego | Opcjonalny mały test margin/radius jeśli ruszamy `app_snackbar.dart` |

**Nie** update-golden poza ekranami/widgetami z ALLOWED LIST.

---

## 13) Baseline (Turn A)

### `flutter analyze`

```
248 issues found. (ran in 4.6s)
```

- **errors:** 0  
- **warnings:** 148 (pre-existing; m.in. unused imports w calendar widgets)  
- reszta: info  
**Nie naprawiamy** w Stage 8.

### `flutter test`

```
00:20 +443 -4: Some tests failed.
```

Failing (pre-existing; **nie** fix w Turn A):

1. `test/goldens/stage_5a_finance_decision_test.dart` — `overview 430@1.0`
2. `test/goldens/stage_5b_split_selector_test.dart` — `add sheet 390@2.0`
3. `test/recovery_code_onboarding_test.dart` — `registerWorkspace: no client E2E setup, tour starts at step 2`
4. `test/services/cookie_consent_controller_test.dart` — `first visit shows collapsed banner`

### Backend `npm test`

**NOT RUN** — backend nietknięty w app PR Stage 8.

---

## 14) Turn B plan (po `GO stage 8` + odpowiedziach)

1. Branch `rebrand/stage-8` from `origin/rebrand/integration`.
2. Tag rollback: `pre-stage-8` na head integration (przed prośbą o merge).
3. Wygenerować source ikony → `dart run flutter_launcher_icons` (iOS only).
4. Splash wg pyt. 4.
5. Widget/theme/snackbar/PDF wg ALLOWED LIST.
6. `flutter analyze` / `flutter test`; goldeny stage_8; screenshots BEFORE/AFTER.
7. PR → `rebrand/integration` (template D); merge dopiero po `MERGE OK`.

---

## Open questions

Zob. **Pytania 1–9** w PODSUMOWANIU. Bez odpowiedzi na **1, 2, 4, 5** nie startuję generowania ikon ani zależności splash.


---

## 15) Turn B — wykonanie (1 Dec 2026)

### Decyzje Kingi przy GO
1A `bg`/`onBrand`/`darkText` → `#F5EEE4` (token + księga + TD10)  
2B ikona powiadomień tylko `assets/branding/` (Android wiring później)

### Zrobione
- iOS AppIcon wszystkie rozmiary + source `coparentes-app-icon-1024.png` (znak na muślinie)
- Splash: `LaunchScreen.storyboard` bg `#F5EEE4` + LaunchImage 1x/2x/3x
- `flutter_launcher_icons`: `android: false` (android/** nietknięte)
- `BrandTokens.bg` / `onBrand` / `darkText` = `#F5EEE4`; księga §3/§4 + TD10
- `progressIndicatorTheme` = brand teal `#115A51`
- `app_snackbar` radius 0
- PDF header: logo znak + Hanken + brand teal (bez Newsreader)
- Monochrome notification assets w `assets/branding/ic_notification_white*.png`
- Empty states: **pominięte**; maile: **później**

### Baseline po Turn B
```
flutter analyze: 248 issues found (0 errors) — bez nowych errorów
flutter test: +446 -2
```
Pre-existing (nie fixowane):
1. `test/recovery_code_onboarding_test.dart` — registerWorkspace tour step 2
2. `test/services/cookie_consent_controller_test.dart` — first visit collapsed banner

Goldeny: `flutter test test/goldens --update-goldens` → all passed (tło muślin).

Screenshots script: **NOT RUN** (README w `docs/rebrand/screens/stage-8/`).

Tag rollback: `pre-stage-8` → `66cee94d…` (`origin/rebrand/integration`).

### Pliki spoza pierwotnej listy stage (zatwierdzone / konieczne)
- `lib/theme/brand_tokens.dart`, `docs/rebrand/coparentes-brand-guidelines.md` — pyt. 1A
- `test/theme/brand_tokens_*.dart`, `test/features/child/child_stone_palette_test.dart`, `test/app_icon_guard_test.dart` — asercje po TD10
- `test/goldens/stage_*` (wszystkie) — update po zmianie `bg`
- `assets/branding/ic_notification_white*.png` — pyt. 2B
