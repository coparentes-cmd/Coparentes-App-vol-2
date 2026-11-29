# Stage 1c — Impact report (Turn A, analysis only)

**Turn:** A only (no code yet)  
**Date:** 29 Nov 2026  
**Analyzed from:** workspace on `rebrand/stage-1b` @ `85b6805` (clean; ancestor of `origin/rebrand/integration`); gate refs = `origin/*`  
**Prerequisite:** Stage 1b merged into `rebrand/integration` (#13) — confirmed (`8a56df7…`).

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** w miejscach z `BrandLogo` (głównie auth) pojawi się **przekolorowane logo** (dwa domki + łuki + napis) wg brandu; na ciemnym tle — logo na **kremowej „pigułce”**. Ikona aplikacji / splash = Stage 8 (bez zmian).
2. **Ryzyko:** **NISKIE** (tylko assety + implementacja `BrandLogo`; API widgetu bez zmian; bez API/DB/auth/logiki).
3. **Co mogłoby się zepsuć:** złe proporcje / rozmazane PNG; auth screens wyglądają inaczej (C4: visual only — OK); Start nadal stare logo (poza listą); brak `flutter_svg` → tylko PNG.
4. **Zapobieganie:** tylko ALLOWED LIST; zachować konstruktor `BrandLogo`; goldeny light + dark-pill; stare pliki `coparentes-logo*.png` nie usuwamy bez Twojej decyzji; nie dodajemy zależności.
5. **Pytania do Kingi (numerowane):**
   1. **Kompozycja `BrandLogo`** — dziś: stary PNG znaku + `Text('Coparentes')`. Wytyczne §2: `logo_poziome` = znak + wordmark w jednym pliku. Potwierdzasz przełączenie na **jeden** asset `logo_poziome` (bez osobnego `Text`)?
   2. **Stare pliki** (`assets/branding/coparentes-logo.png`, `coparentes-logo-white-wordmark.png`, `coparentes-logo.svg`) — **zostawić** (dashboard_home i role_selection nadal je ładują poza listą), a nowe dodać jako `logo_poziome.png` / `logo_znak.png` (+ `@2x`/`@3x`)? Czy nadpisać stare nazwy?
   3. **Cream pill** (`onDarkBackground: true`): tło `BrandTokens.creamLight`, padding **16×30**, **w pełni zaokrąglone końce** (wyjątek §2 / §255 guidelines — jedyny allowed rounded container). OK?
   4. **`logo_znak`** — wyeksportować PNG już w 1c (ALLOWED `assets/branding/**`), ale **nie** podłączać do `BrandLogo` (API bez nowego wariantu; Stage 2 użyje znaku na horyzoncie)?
   5. **`pubspec.yaml`** — folder `assets/branding/` już jest na liście assetów. Zmiana pliku tylko jeśli trzeba dodać ścieżkę / komentarz; inaczej **bez edycji** pubspec — OK?
   6. **Goldeny** — nowe `test/goldens/stage_1c/**`: `BrandLogo` na jasnym tle + na ciemnym z pill; warianty width 360/390/430 i textScale 1.3/2.0 — OK?
   7. **ALLOWED LIST Turn B** — dodać `docs/rebrand/impact-stage-1c.md` (aktualizacja po Turn B)?

---

## 1) Git gate

- `git fetch`: OK
- Working tree: **czyste** (`git status --porcelain` puste)
- Stage 1b: **domknięte** na `origin/rebrand/integration` (#13)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `8a56df76bda6422b2f53806acc3bf243c093cb9e` | 2026-11-29 17:48:00 +0100 | Merge pull request #13 from …/rebrand/stage-1b |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 from …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:
- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Uwaga lokalna: lokalny ref `rebrand/integration` jest **za** `origin` (`08701df` vs `8a56df7`); workspace HEAD = tip stage-1b (`85b6805`), ancestor merge’a. Turn B utworzy **`rebrand/stage-1c` from `origin/rebrand/integration`**.

Backend: Stage 1c **nie** rusza backendu. Railway auto-deploy: nie dotyczy (brak PR backend).

---

## 2) ALLOWED LIST (Turn B)

Tylko te ścieżki wolno tworzyć/zmieniać (po GO + odpowiedziach na pytania):

| Path | Action / scope |
|---|---|
| `lib/widgets/brand_widgets.dart` | **tylko** `BrandLogo` body: nowe assety; cream pill gdy `onDarkBackground`; **API bez zmian** (`width`/`height`/`fit`/`onDarkBackground`). Nie ruszać `BrandBackdrop` / `BrandCard` / `BrandGradientPill` poza ewentualnym brakiem potrzeby |
| `assets/branding/**` | Nowe przekolorowane PNG (i opcjonalnie SVG źródłowe w tym folderze): `logo_poziome` + `logo_znak` @1x/@2x/@3x. **Nie** zmieniać app icon / splash (Stage 8). Stare pliki: wg pyt. 2 |
| `pubspec.yaml` | Tylko jeśli konieczna deklaracja assetów (pyt. 5); bez nowych dependencies |
| `test/goldens/**` | Nowe goldeny Stage 1c (BrandLogo light + dark pill + variants) |
| `docs/rebrand/impact-stage-1c.md` | Ten raport + raw summaries po Turn B (pyt. 7) |

**Źródła do przekolorowania (read-only w Turn A; w Turn B kopia/export do `assets/branding/**`):**
- `docs/rebrand/assets/logo_poziome.svg` — fill placeholders: left `#22B4A1`, right `#7D2495`, arcs `#F97154`, wordmark `#393630`
- `docs/rebrand/assets/logo_znak.svg` — te same trzy kolory znaku (bez wordmark)

**Mapowanie kolorów (§2):**

| Część | Placeholder w SVG | Brand |
|---|---|---|
| Left house | `#22B4A1` | acqua `#628981` (`BrandTokens.acqua`) |
| Right house | `#7D2495` | terracotta `#963417` (`BrandTokens.action`) — **wyjątek logo w §2** wobec „terracotta only for actions” |
| Arcs | `#F97154` | solace `#CF893A` (`BrandTokens.solace`) |
| Wordmark | `#393630` | olive `#3B3F21` (`BrandTokens.olive`) |

**`flutter_svg`:** **brak** w `pubspec.yaml` / `pubspec.lock` → **nie dodajemy**; ścieżka = export PNG @1x/@2x/@3x.

**Poza listą = violation.** W szczególności **nie** w 1c:
- `lib/features/parent/widgets/dashboard_home.dart` (bezpośredni `Image.asset('…/coparentes-logo.png')` — Stage 2)
- `lib/screens/auth/role_selection_screen.dart` (`coparentes-logo-white-wordmark.png` — owning auth stage / C4 później)
- App icon / splash / `flutter_launcher_icons` output — Stage 8
- `web/**`, `netlify.toml`, `main`, backend, providers, models

---

## 3) Symbol impact — LIVE usages

LIVE file: `lib/widgets/brand_widgets.dart` (inventory: brand_widgets live).

### `BrandLogo` (zmieniamy **implementację**, nie API)

| Call site | Path | Args | Notes |
|---|---|---|---|
| Definition | `lib/widgets/brand_widgets.dart` | `width` default 168, `height` 54, `fit`, `onDarkBackground` default false | Dziś: `Image.asset('assets/branding/coparentes-logo.png')` + `Text('Coparentes')`; `onDarkBackground` zmienia tylko kolor tekstu |
| Consent reg | `lib/screens/auth/consent_registration_screen.dart:274` | `width: 168, height: 54` | Poza listą — wizualnie podąży za widgetem |
| Invite partner | `lib/screens/auth/invite_partner_screen.dart:107` | `160×44` | j.w. |
| Paywall | `lib/screens/auth/paywall_screen.dart:99` | `160×44` | j.w. |
| Post-register child | `lib/screens/auth/post_register_add_child_screen.dart:122` | `160×44` | j.w. |
| OTP | `lib/screens/auth/otp_verification_screen.dart:223` | `112×34` | j.w. |
| Role selection fallback | `lib/screens/auth/role_selection_screen.dart:1359` | `220×56` | tylko `errorBuilder` przy white-wordmark PNG |
| Goldens 1b | `test/goldens/stage_1b_theme_widgets_test.dart` | import brand_widgets; **nie** renderuje `BrandLogo` | tylko `BrandCard` / nav |

**`onDarkBackground: true`:** **0** call sites w `lib/` / `test/` / `integration_test/` dziś. Implementujemy pill dla zgodności API + golden dark; brak zmian nawigacji/call sites poza listą.

### Bez zmian API (nie ruszamy poza BrandLogo)

| Symbol | Usages | 1c |
|---|---|---|
| `BrandBackdrop` | OTP, consent_registration | bez zmian |
| `BrandCard` | OTP, consent, role_selection, goldens 1b | bez zmian |
| `BrandGradientPill` | OTP | bez zmian |

### Assety poza `BrandLogo` (nie edytujemy call sites)

| Asset | Usages |
|---|---|
| `assets/branding/coparentes-logo.png` | `BrandLogo` (dziś) + `dashboard_home.dart:142` |
| `assets/branding/coparentes-logo-white-wordmark.png` | `role_selection_screen.dart:1353` |
| `assets/branding/coparentes-app-icon-1024.png` | pubspec launcher + `test/app_icon_guard_test.dart` — **Stage 8** |
| `assets/branding/demo-horse.png` | role_selection — bez zmian |

Backend: **brak** (logo nie dotyczy API).

---

## 4) Web impact

- Praca wyłącznie na branchu `rebrand/stage-1c` → PR do `rebrand/integration`.
- **Nic nie trafia na `main`** (C1 / WEB UNTOUCHABLE).
- Shared Flutter codebase: zmiana `BrandLogo` + assetów **będzie** w forkach mobile; web na `main` bez merge.
- Pytanie (nie robimy w 1c): czy web kiedyś powinien dostać te same assety — decyzja C18 (web later, own plan).

---

## 5) Dependent tabs / features

| Area | Impact 1c |
|---|---|
| Start | **Brak** zmiany w dashboard_home (stary PNG zostaje do Stage 2) |
| Czat | bez zmian (C13) |
| Kalendarz | bez zmian |
| Finanse | bez zmian |
| Dokumenty/Eksport | bez zmian |
| Dziecko (child login) | bez zmian |
| Ustawienia | bez zmian |
| login/registration/onboarding/recovery | **wizualnie** logo przez `BrandLogo` (C4 visual only); logika bez zmian |
| demo mode & seed | bez zmian |
| offline sync | bez zmian |
| E2E encryption | bez zmian |
| push notifications | bez zmian |
| English overlay | bez zmian (brak nowych stringów UI; wordmark w assetcie) |
| analytics events | bez zmian |

---

## 6) Risk level

**LOW / NISKIE**

Uzasadnienie: prezentacja logo + assety; API `BrandLogo` zachowane; brak modeli/API/DB/auth/encryption/payments/onboarding state.  
Nie MEDIUM/HIGH: brak ThemeData globalnego, brak kontraktu API.

Uwagi ryzyka operacyjnego (nie podbijają do MEDIUM):
- Export PNG bez lokalnego Inkscape/`rsvg-convert` — Turn B użyje zamiany fill w SVG + rasteryzacji dostępnej w środowisku (np. Python/`qlmanage`/inny lokalny tool); bez dodawania `flutter_svg`.
- Auth screens zmienią wygląd logo „przy okazji” — zgodne z C4.

---

## 7) Testy — pokrycie i luki

### Istniejące

- `test/goldens/stage_1b_theme_widgets_test.dart` — BrandCard / nav; **nie** BrandLogo
- `test/app_icon_guard_test.dart` — app icon 1024 (Stage 8; nie ruszamy)
- Brak dedykowanego testu `BrandLogo`

### Luki do wypełnienia w Turn B

1. `test/goldens/stage_1c/**` (lub równoważna ścieżka pod `test/goldens/**`):
   - `BrandLogo` na `BrandTokens.bg` (light)
   - `BrandLogo(onDarkBackground: true)` na `BrandTokens.ink` / olive (cream pill)
   - Warianty width **360 / 390 / 430** i textScale **1.3 / 2.0** (protokół) — lista w PR
2. Opcjonalnie lekki widget test: `find.byType(BrandLogo)` + brak wyjątku przy missing asset (errorBuilder zachowany jeśli nadal używany)

### Pre-existing failures (nie naprawiamy w 1c)

- `test/recovery_code_onboarding_test.dart` — `Expected: <2>`, `Actual: <null>`
- `test/services/cookie_consent_controller_test.dart` — `Expected: true`, `Actual: <false>`

---

## 8) Baseline (Turn A raw)

`flutter analyze`
```
502 issues found. (ran in 3.7s)
```
(0 errors; ~392 warnings; ~110 info — pre-existing; zgodne z rzędem wielkości Stage 1b)

`flutter test`
```
00:12 +260 -2: Some tests failed.
```

Failing tests (pre-existing, same as Stage 1b):
- `test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2`
- `test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner`

Backend `npm test`: **NOT RUN** — Stage 1c nie dotyka backendu.

---

## 8b) Turn B verification (po GO)

Decyzje Kingi: **ok go** = tak na pyt. 1–7 + GO stage 1c  
(jeden asset `logo_poziome`; stare pliki zostają; cream pill; `logo_znak` export bez API; pubspec tylko 2.0x/3.0x; goldeny; impact na liście).

`flutter analyze`
```
502 issues found. (ran in 2.8s)
```
(0 nowych względem Turn A)

`flutter test`
```
00:13 +264 -2: Some tests failed.
```
(+4 = `test/goldens/stage_1c_brand_logo_test.dart`; te same 2 pre-existing failures)

Goldens created:
- `test/goldens/stage_1c/logo_light_390_1_0.png`
- `test/goldens/stage_1c/logo_light_360_2_0.png`
- `test/goldens/stage_1c/logo_dark_pill_390_1_0.png`
- `test/goldens/stage_1c/logo_dark_pill_430_1_3.png`

Screenshots iOS BEFORE/AFTER (`integration_test/screenshots_test.dart`): **NOT RUN** — script poza ALLOWED LIST 1c; brak rozszerzenia listy.

Tag rollback: `pre-stage-1c` → `8a56df76bda6422b2f53806acc3bf243c093cb9e` (`origin/rebrand/integration` tip przed stage).

---

## 9) Plan Turn B (po GO) — skrót

1. Branch `rebrand/stage-1c` from `origin/rebrand/integration`.
2. Tag `pre-stage-1c` na tipie integration (przed prośbą o merge).
3. Przekolorować SVG (§2) → export PNG @1x/@2x/@3x do `assets/branding/` (`logo_poziome`, `logo_znak`).
4. `BrandLogo`: asset poziomy; przy `onDarkBackground` — cream pill (`creamLight`, padding 16×30, stadium radius); API bez zmian.
5. Goldeny stage_1c (lista w PR).
6. `flutter analyze` / `flutter test` — bez nowych faili względem baseline.
7. Screenshots iOS BEFORE (`integration`) / AFTER (`stage-1c`) → `docs/rebrand/screens/stage-1c/` jeśli script pokazuje BrandLogo; inaczej NOT RUN + uzasadnienie (auth może wymagać rozszerzenia scriptu — allowed tylko jeśli script jest na liście; **nie jest** → screenshots tylko jeśli istniejący script już trafia w ekran z logo, inaczej NOT RUN / pytanie).
8. PR → `rebrand/integration`; merge dopiero po `MERGE OK`.

**Uwaga screenshots:** `integration_test/screenshots_test.dart` **nie** jest na ALLOWED LIST 1c. Jeśli BEFORE/AFTER wymaga zmiany scriptu — STOP i pytaj o rozszerzenie listy; nie edytować poza listą.

---

## 10) Open questions (poza numerowanymi)

- Minimal size / clear space logo: `TODO (not decided)` w guidelines §2 — nie wymyślamy.
- Monochrome version: `TODO (not decided)` — poza 1c.
- Czy cream pill ma Semantics / label „Coparentes” (wordmark w bitmapie) — opcjonalnie w Turn B jeśli golden/a11y tego wymaga; bez nowych stringów `tr()`.
