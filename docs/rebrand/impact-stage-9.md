# Stage 9 — Impact report (Turn A + Turn B)

**Turn:** B — po GO (2 Dec 2026: „zostaw kolory które są i go”)  
**Branch:** `rebrand/stage-9` from `origin/rebrand/integration` @ `4ac17c8`  
**Tag rollback:** `pre-stage-9` → `4ac17c8`  
**Backend w tym PR:** **brak**  
**REVIEW GATE (C12):** **NIE**

### DECISIONS FROM KINGA (2 Dec 2026 — locked)

1. **Kolory zostają** — cookie, login/role_selection, child overlay, `errorColor` alias — **bez** token-swap.  
2. EXCEPTION → pusta: leftovers w `final-review.md`; child = księga §9.  
3. Defaults Turn B: Poppins/Inter **usuń**; @Deprecated zero-usage **usuń**; wersja **`1.1.0+1`**; docs release/final-review.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** to nie jest nowa funkcja — domknięcie rebrandu: poprawki kolorów tylko na liście EXCEPTION, sprzątanie martwych fontów/stałych, numer wersji, checklista TestFlight + plan App Store. Czat i Dokumenty **zostają** off-brand do fazy C13.
2. **Ryzyko:** **NISKIE** (kolory na 1–2 plikach EXCEPTION + docs + bump wersji). ŚREDNIE tylko jeśli zdecydujesz mapować cookie banner (niebieski link / gradient) agresywnie na teal — może zmienić czytelność zgód.
3. **Co mogłoby się zepsuć:** przypadkowa zmiana layoutu Czat/Dokumenty; usunięcie Poppins/Inter gdy jakiś test jeszcze ładuje rodzinę; bump wersji bez Twojej liczby; merge w `main` (tego **nie** robimy).
4. **Zapobieganie:** tylko ALLOWED LIST; Czat/Dokumenty → `final-review.md` (C13), zero layoutu; testy fontów/aliasów po usunięciach; PR → `rebrand/integration`, release PR → `mobile/main` dopiero po `RELEASE OK`.
5. **Pytania (ponumerowane):**
   1. **Cookie banner** (`cookie_consent_banner.dart`): **A)** zamień tylko tusz/tła na `BrandTokens` (ink/muted/paper/bg), zostaw niebieski link + gradient emerald/electric/coral jako „semantyka cookies” do C13 / **B)** pełna mapa na tokeny (electric→brand, linkBlue→brand, emerald→success, coral→accent/error; **bez** zmiany layoutu/radius) / **C)** zostaw całość w EXCEPTION → przenieś do `final-review.md`, nie ruszaj w 9?
   2. **Login / role_selection:** `Colors.white` + `AppTheme.yellowColor` — **A)** tylko podmiana kolorów na tokeny (`onBrand` / `solace` / `ink`) bez ruszania radius 14/18 / **B)** pomiń (uzasadnij w final-review)?
   3. **Child dashboard** fade `Color(0x00181A0C)` + gradient: **A)** zostaw jako wyjątek księgi §9 (stones/overlay) i **usuń z EXCEPTION list** jako zamknięty / **B)** zostaw na EXCEPTION?
   4. **Wersja:** dziś `1.0.0+1` (także na `main`). Propozycja RC: **`1.1.0+1`** albo **`1.0.0+2`** — którą wybrać?
   5. **Poppins / Inter** (assets + `pubspec` + OFL w `main.dart` + `test/fonts` / `flutter_test_config`): **A)** usuń na branchu rebrand (web `main` nietknięty) / **B)** zostaw?
   6. **@Deprecated zero-usage** w `AppTheme`: `primaryDark`, `primaryLight`, `brandHeaderBlue`, `immutableBadge`, `observerColor`, `radiusLg`, `radiusXl` (+ ewentualnie `cardColor` tylko w teście) oraz `BrandTokens.space2` (tylko test) — **A)** usuń / **B)** zostaw?
   7. **`AppTheme.errorColor` = `BrandTokens.action` (teal)** — 38 call sites używa „error” jako teal. Czy w 9 **tylko** zmienić alias w `app_theme.dart` na `BrandTokens.error` (globalny look błędów, bez edycji ekranów)? **A)** tak / **B)** nie — opisz w final-review na później?
   8. Numeracja TestFlight / who uploads: build z **`~/development/Coparentes-App-vol-2-main`** (nie Desktop/iCloud) — **OK**?

---

## 1) Git gate

- `git fetch`: OK  
- Working tree: **czyste**  
- Current branch: `rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `4ac17c8204613f70a9994a5c7509a417d7ebb22a` | 2026-12-02 11:04:01 +0100 | Merge pull request #36 …/rebrand/stage-r2 |
| `origin/mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam tip co mobile/main) |

Divergence:
- `rebrand/integration..origin/main` → **0**
- `rebrand/integration..origin/mobile/main` → **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Po GO: branch `rebrand/stage-9` z `origin/rebrand/integration`.

---

## 2) Inventory EXCEPTION list (LIVE) — stan na Turn A

Źródło: `docs/rebrand/inventory.md` § EXCEPTIONS:

| # | Path | Stan skanu 2 Dec 2026 | Propozycja Stage 9 |
|---|---|---|---|
| 1 | `lib/screens/auth/role_selection_screen.dart` | Brak `Color(0x…)`; są `Colors.white`, `AppTheme.yellowColor` (L436/440), lokalne `BorderRadius.circular(dense ? 14 : 18)` | Tylko **kolory** → tokeny (pyt. 2). Radius **nie** (zakaz layoutu) → final-review jeśli zostanie |
| 2 | `lib/features/child/child_dashboard.dart` | Gradient + `Color(0x00181A0C)` przy grass overlay | Księga §9 **zezwala** na stones/overlay — **nie** „naprawiać” na token flat (pyt. 3) |
| 3 | `lib/widgets/cookie_consent_banner.dart` | 18× `Color(0x…)`, blue `#0080FF` / `#0A5ECB`, gradient emerald→electric→coral, radius 12/14/18/999 | Tylko kolory wg pyt. 1; **bez** layout/radius |

**Cel Stage 9 (brief):** po Turn B lista EXCEPTION w inventory ma być **pusta** (albo pozycje przeniesione świadomie do `final-review.md` / księgi §9).

**Czat & Dokumenty — NIE w tym stage** (C13): osobna sekcja poniżej + `final-review.md`.

---

## 3) Skan `lib/` — pozostałości off-brand (Turn A)

### 3a) Na EXCEPTION → kandydaci do token-swap (kolor only)

| Symbol / stała | Plik:linie (przybliżone) | Usages | Mapowanie proponowane |
|---|---|---|---|
| `_emerald` `#00C896` | `cookie_consent_banner.dart:16` + thumbs/gradient | tylko ten plik | → `BrandTokens.success` (pyt. 1B) lub zostaw (1A/C) |
| `_electric` `#0080FF` | `:17`, state bg | tylko ten plik | → `BrandTokens.brand` / zostaw |
| `_coral` `#FF6B68` | `:18`, gradient | tylko ten plik | → `BrandTokens.accent` lub `error` / zostaw |
| `_ink` `#111111` | `:19` | tylko ten plik | → `BrandTokens.ink` |
| `_muted` `#5B6470` | `:20` | tylko ten plik | → `BrandTokens.muted` |
| `_linkBlue` `#0A5ECB` | `:21`, links | tylko ten plik | → `BrandTokens.brand` / zostaw |
| overlay / white fills `0x99…` / `0xF7FFFFFF` | cookie banner | tylko ten plik | → `BrandTokens` + opacity / paper |
| `AppTheme.yellowColor` | `role_selection_screen.dart:436,440` | ten plik (+ def) | → `BrandTokens.solace` |
| `Colors.white` (CTA / ikony na brand) | `role_selection_screen.dart` (wiele) | ten plik | → `BrandTokens.onBrand` gdzie tło = brand |

### 3b) Poza EXCEPTION — **nie zmieniać w 9**; uzasadnienie → `docs/rebrand/final-review.md`

| Obszar | Przykłady | Powód |
|---|---|---|
| **Czat (C13)** | `messaging_screen` radius 18/24; `message_bubble` grey/dark `Color(0x…)`; `message_compose_bar` iOS greys; `message_status_indicator` `_readBlue #34B7F1`; `message_tags` Material blue/red/green; `models/messaging.dart` status colours; `thread_tile` + `AppTokens` | Brief: C13; layout+kolor |
| **Dokumenty / Eksport (C13)** | `documents_screen` purple `#F3E5F7` / `#6A1B7A`, radius 12–24, `AppTheme.softShadow`; `exports_screen` radius 8/10/14/20 | Brief: C13 |
| **Custody wizard** | radius 8/12 | poza EXCEPTION; nie Stage 9 |
| **Settings leftovers** | `settings_card` radius 16 + white; `ios_settings_accordion` iOS greys + radius 7/12 | poza EXCEPTION (Stage 6b częściowo); final-review |
| **`lib/theme/app_tokens.dart`** | purple/blue/teal legacy chips; import w `floating_bottom_nav_shell`, `parent_tab_scaffold`, `thread_tile` | dead/legacy palette; nie na EXCEPTION — final-review / osobny cleanup |
| **Dark theme hardcodes** | `app_theme.dart` dark `Color(0xFF0F1521)` itd. | Dark forced off (TD5/C8); nie ruszać w 9 |
| **PDF** | `PdfColors.blue800` nadawca; radius 6 w PDF | Stage 8 residual; nie layout app |
| **Child stones** | `child_stone*.dart` gradients/fills | księga §9 — OK |
| **`BrandTokens` / flags** | `language_flag.dart` PL/UK paints | flagi narodowe — nie brand UI |
| **`pin_lock_*`** | dark greys | poza produktem PIN / poza 9 |

### 3c) Poppins / Inter

- `pubspec.yaml` families Poppins + Inter + pliki w `assets/fonts/`
- `lib/main.dart` LicenseRegistry OFL
- `test/flutter_test_config.dart` + `test/fonts/Poppins*` / `Inter*`
- **Brak** `fontFamily: 'Poppins'|'Inter'` w LIVE `lib/` (login komentarz historyczny; LIVE = Hanken/DMSans/Newsreader)
- `main` (web) to **osobny branch** — usunięcie na rebrand **nie** trafia na Netlify (C1)

### 3d) @Deprecated zero lib-usages (kandydaci do usunięcia)

| Symbol | Call sites w `lib/` (poza `app_theme.dart`) |
|---|---|
| `AppTheme.primaryDark` | 0 |
| `AppTheme.primaryLight` | 0 |
| `AppTheme.brandHeaderBlue` | 0 |
| `AppTheme.immutableBadge` | 0 |
| `AppTheme.observerColor` | 0 |
| `AppTheme.radiusLg` | 0 |
| `AppTheme.radiusXl` | 0 |
| `AppTheme.cardColor` | 0 w lib (1× test) |
| `BrandTokens.space2` | 0 w lib (1× test expect) |

**NIE usuwać w 9 (nadal używane):** `primaryTeal`, `errorColor`, `successColor`, `textPrimary`/`Secondary`, `dividerColor`, `softShadow`, `brandGradient`, `yellowColor` (role_selection), itd.

---

## 4) ALLOWED LIST (Turn B — tylko po GO)

| Path | Scope |
|---|---|
| `lib/widgets/cookie_consent_banner.dart` | **tylko** podmiana kolorów → tokeny wg odpowiedzi pyt. 1; **bez** layout/radius/kopi |
| `lib/screens/auth/role_selection_screen.dart` | **tylko** kolory (`Colors.white` / `yellowColor` → tokeny) jeśli pyt. 2 = A; **bez** zmiany radius/struktury |
| `lib/features/child/child_dashboard.dart` | **tylko** jeśli pyt. 3 wymaga zapisu/komentarza; **nie** usuwać gradientu §9 |
| `lib/theme/app_theme.dart` | usunięcie @Deprecated **zero-usage** (pyt. 6); opcjonalnie alias `errorColor`→`BrandTokens.error` (pyt. 7) |
| `lib/theme/brand_tokens.dart` | usunięcie `space2` jeśli pyt. 6 = A |
| `pubspec.yaml` | bump `version:`; usunięcie families Poppins/Inter jeśli pyt. 5 = A |
| `assets/fonts/Poppins*` / `Inter*` / licenses OFL tych fontów | usunięcie jeśli pyt. 5 = A |
| `lib/main.dart` | LicenseRegistry bez Poppins/Inter jeśli pyt. 5 = A |
| `test/flutter_test_config.dart` + `test/fonts/Poppins*` / `Inter*` | sync z usunięciem fontów |
| `test/theme/app_theme_stage_1b_test.dart` / `test/theme/brand_tokens_test.dart` | asercje po usunięciu aliasów/space2 |
| `docs/rebrand/inventory.md` | EXCEPTION list → pusta / przeniesienia |
| `docs/rebrand/final-review.md` | **nowy** — leftover poza EXCEPTION + pełna lista Czat/Dokumenty (C13) + contrast/a11y notatki |
| `docs/rebrand/release.md` | **nowy** — TestFlight kroki, phased 7 dni, settle flag C14, rollback |
| `docs/rebrand/release-notes-pl.md` (lub sekcja w release.md) | notatki PL dla testerów |
| `docs/rebrand/impact-stage-9.md` | ten raport + Turn B results |
| `docs/rebrand/screens/stage-9/**` | BEFORE/AFTER ze screenshot script (jeśli uruchomione) |
| `integration_test/screenshots_test.dart` | tylko jeśli trzeba dotrzeć do ekranu z EXCEPTION (bez Czat layout) |

**NOT allowed:** `lib/features/messaging/**`, `lib/screens/documents/**`, `lib/screens/exports/**` (poza ewentualnym non-touch), `web/**`, `netlify.toml`, backend, providers, billing, F3 Stripe, layout/radius poza token-colour na EXCEPTION.

---

## 5) Contrast audit (§4) — Turn A (read-only)

Pary z księgi §4 (ink/muted/brand/warn/error na `bg`/`card`/`brand`) — **OK w tokenach**.

**Ryzyka kontrastu / a11y do wpisania w `final-review.md` (nie fix w 9 poza EXCEPTION):**

| Miejsce | Issue |
|---|---|
| Cookie `_linkBlue` na białym | nie brand; blue off-palette |
| Cookie gradient text | zależeć od mapowania (pyt. 1) |
| Czat `_readBlue`, grey bubbles | C13 |
| Dokumenty purple text `#6A1B7A` | C13; purple zakazane poza logo |
| `AppTheme.errorColor` = teal | snackbary „błąd” wyglądają jak CTA (pyt. 7) |
| `success` `#198779` na `bg` | 3.8:1 — tylko large/graphics (§4) — sprawdzić czy gdzieś body text |

**VoiceOver / textScale 2.0:** goldeny stage_* już pokrywają wiele ekranów @ ts20; pełny pass VoiceOver = **Kinga na symulatorze / TestFlight** (Turn B: checklista w release.md). Cursor: smoke screenshot script — status w Turn B (Desktop = ryzyko codesign → prefer `~/development/...`).

---

## 6) Czat & Dokumenty — input do C13 (skrót; pełnia w `final-review.md`)

### Czat
- Radius > 0: sheets 20–24, tiles 14–18, chips 999, bubbles 8–12
- Hard greys / WhatsApp-like blues (`message_status_indicator`, compose bar)
- Tag colours Material (`message_tags.dart`, `models/messaging.dart`)
- `AppTokens` thread divider / chip idle
- Dead `e2e_unlock_sheet` (poza C13 cleanup)

### Dokumenty / Eksport
- Purple empty/info panels (`#F3E5F7`, `#6A1B7A`, `#EBD3F2`)
- Red error panel Material
- Radius 12–24 + `softShadow`
- Exports radius 8/10/14/20

---

## 7) Web impact (read-only)

- Praca na `rebrand/stage-9` → PR → `rebrand/integration`. **Nic nie idzie na `main` / Netlify.**
- `git log origin/rebrand/integration..origin/main` = **puste**
- Produkcja web nadal z `main` @ `104250bb…` — **bez zmian z tego planu**
- Cookie banner jest shared: paint na rebrand widoczny gdy ktoś odpali web **z** integration (nie prod)

---

## 8) Dependent tabs / features

| Area | Impact Stage 9 |
|---|---|
| Start / Kalendarz / Finanse / Ustawienia hub | tylko jeśli `errorColor` alias (pyt. 7) |
| Czat / Dokumenty / Eksport | **brak zmian kodu** — lista C13 |
| Dziecko | overlay bez zmian (pyt. 3) |
| Login / role_selection | opcjonalny colour swap |
| Cookie consent | opcjonalny colour swap (web+mobile shared na branchu) |
| Demo / offline / E2E / push / analytics | brak |
| Payments / Stripe / IAP | brak (F3 nadal osobny branch) |
| Settle `settle_batch` | **nie kod** — Kinga flaga ON dla `test-rebrand-*` na TestFlight (C14) |

---

## 9) Risk

**LOW** — presentation/docs/version; no models/API/DB/auth/encryption/payments logic.

Podbicie do **MEDIUM** tylko przy pyt. 1B (cookie semantyka) lub pyt. 7A (globalny look błędów).

---

## 10) Tests

### Keep green
- `test/theme/app_theme_stage_1b_test.dart` / `brand_tokens_test.dart` — zaktualizować po usunięciach
- `test/services/cookie_consent_controller_test.dart` — **pre-existing fail** (known_failures)
- Wszystkie stage goldeny — nie update poza ekranami dotkniętymi EXCEPTION (jeśli wygląd cookie/login się zmieni → goldeny tylko tych powierzchni jeśli istnieją)

### Gaps → Turn B
1. Po colour swap cookie/login: smoke + ewentualne goldeny jeśli są
2. Po usunięciu fontów: `flutter test` bez brakujących assetów
3. Screenshot script BEFORE (integration) / AFTER (stage-9) — lub **NOT RUN** + powód
4. `final-review.md` + `release.md` + release notes PL

### Baseline pre-existing failures
1. `test/recovery_code_onboarding_test.dart` — Expected `2`, Actual `null`
2. `test/services/cookie_consent_controller_test.dart` — Expected `true`, Actual `false`

---

## 11) Baseline (raw)

### `flutter analyze`

```
258 issues found. (ran in 3.5s)
```

- `error •`: **0**
- `warning •`: **148** (pre-existing)
- `info •`: **110** (pre-existing)

### `flutter test`

```
00:21 +479 -2: Some tests failed.
```

Failing = tylko `known_failures.txt` (2 testy powyżej).

Backend `npm test`: **NOT RUN** (backend not in scope).

---

## 12) Version / TestFlight / release (plan Turn B — bez uploadu)

**Dziś:** `pubspec.yaml` → `version: 1.0.0+1` (także `origin/main`).

**Po GO:** bump wg pyt. 4; release notes PL w docs.

**Build (Kinga / human — Cursor NIE uploaduje):**

1. Pracuj z `~/development/Coparentes-App-vol-2-main` (poza iCloud Desktop — codesign).
2. `git checkout rebrand/integration` (po merge Stage 9) && `git pull`.
3. `flutter clean && flutter pub get`
4. Xcode → Archive (Runner, Any iOS Device) **albo**  
   `flutter build ipa --release` (z właściwym signing team).
5. Organizer → **Distribute App** → App Store Connect → Upload.
6. App Store Connect → TestFlight → zbuduj grupę testerów → whatsnew = release notes PL.
7. Flaga `settle_batch` ON **tylko** dla workspace `test-rebrand-*` (komenda z `docs/rebrand/release-backend.md`).
8. Kinga: pełny smoke E + settle+undo < 1 h.
9. Po **`RELEASE OK`** + 2× PASS (B2): PR `rebrand/integration` → `mobile/main` (**nie** `main`). Cursor **nie** merguje.

**Rollback (mobile):** (1) pauza phased App Store (2) `settle_batch` OFF (3) hotfix z tagu `pre-rebrand` / revert przez review. Backend additive — redeploy poprzedniego Railway; **nie** drop table. Web nietknięty.

---

## 13) Open questions / notes

- F3 Stripe zostaje na `feature/f3-*` — Stage 9 **nie** merguje F3.
- `mobile/main` nadal = tip `main` (pre-rebrand) — release PR po TestFlight.
- Tag rollback Stage 9: `pre-stage-9` na head integration **przed** merge PR stage-9.
- AI REVIEW GATE / B2: wg planu przy release PR; Stage 9 app PR = bez REVIEW GATE (jak R2).

---

## 14) Turn B results (2 Dec 2026)

### GO applied
- Kolory ekranów / EXCEPTION: **bez zmian**
- Poppins/Inter: usunięte (assets, pubspec, OFL, test fonts/config)
- @Deprecated zero-usage + `space2` + `cardColor`: usunięte; testy theme zaktualizowane
- Version: `1.1.0+1`
- Docs: `final-review.md`, `release.md`, `release-notes-pl.md`; inventory EXCEPTION **pusta**

### Screenshots
- BEFORE/AFTER `integration_test/screenshots_test.dart`: **NOT RUN** (workspace Desktop/iCloud codesign risk; pełny smoke = Kinga TestFlight wg `release.md`)

### Commands
```
flutter analyze
258 issues found. (ran in 4.9s)   # error •: 0

flutter test
00:26 +479 -2: Some tests failed.
```
Pre-existing only (`known_failures.txt`):
- `test/recovery_code_onboarding_test.dart`
- `test/services/cookie_consent_controller_test.dart`

Theme suite after removals: **All tests passed.**

### Tag / PR
- Tag `pre-stage-9` @ `4ac17c8` — push + PR → `rebrand/integration` po commitach.
