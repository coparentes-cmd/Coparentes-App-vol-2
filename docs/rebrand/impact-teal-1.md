# Impact report — Teal T1 (brand book, tokens, rules)

**Branch (Turn B):** `rebrand/teal-1` from `rebrand/integration` @ `2d044a34`  
**Date:** 30 Nov 2026  
**Turn:** A (analysis only)  
**Source:** brand book v2.0 §3, §4, §11, §13; TOKEN MAP + DECISIONS TD1–TD6 (prompt 30 Nov 2026)

---

## PODSUMOWANIE DLA KINGI

1. **Co się zmieni dla użytkownika:** po GO T1 kolory w całej aplikacji przejdą z palety F (oliwka / terracotta / acqua) na Teal — tło jaśniejsze (`#FBF9F7`), przyciski i Parent A w głębokim teal (`#115A51`), bez zmiany układu ekranów.
2. **Ryzyko:** ŚREDNIE (szeroka zmiana wyglądu, zero logiki biznesowej / API / backendu).
3. **Co może pójść nie tak:** (a) linie dziś rysowane `BrandTokens.olive` staną się prawie czarne `#1D1B17` i będą cięższe wizualnie; (b) tekst w kolorze `parentB` (np. Finanse) stanie się `#D7F7F3` i zniknie na tle; (c) wszystkie 84 goldeny zmienią kolor.
4. **Jak temu zapobiegamy:** nowe testy kontrastu z book §4; update wszystkich goldenów w T1; lista miejsc „ciężka linia / zły tekst” poniżej — poprawki layoutu w T3–T5, nie w T1; web/`main` nietknięte.
5. **Pytania do Kingi (ponumerowane):**
   1. Konflikt nazw: dziś `BrandTokens.line` to `BorderSide`, a book chce Color `--line`. OK dodać Color `lineColor` (= `#7AE6D8`) i podpiąć pod istniejący `BorderSide line`, bez usuwania nazwy `line`?
   2. Po T1 tekst `BrandTokens.parentB` w `split_overview_card.dart` będzie prawie niewidoczny — akceptujesz to do T5 (DATA / legendy), czy w T1 mam wyjątek (zostawić stary hex tylko dla tego użycia)? *Propozycja: akceptować do T5, zero wyjątków hex poza tokenami.*
   3. `headerParentA` w T1 idzie tymczasowo na `#D7F7F3` (jak w TOKEN MAP); ciemny header Parent A (`#115A51`) dopiero w T3 — potwierdzasz?
   4. TD6 (DATA palette kategorii/dzieci): potwierdzasz już teraz, czy czekamy na GO T5? (nie blokuje T1)
   5. Stage 6b (Ustawienia) zostaje wstrzymany (TD1) — T1 tylko przebarwia tokeny; OK?

---

## 1. Git baseline (Turn A step 1)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `rebrand/integration` (HEAD, clean) | `2d044a34f1afefd43d5ac3c13a6995c4ea1d19a1` | 2026-11-30 21:36 +0100 | Merge PR #25 stage-7b |
| `main` | `ec295c7406afa584811843501f21766b57008f80` | 2026-11-12 09:16 +0100 | Use Poppins and Inter on the login screen only. |
| `mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13 +0100 | Merge PR #7 f2b-on-f3 |

- Working tree: **clean** (po przeniesieniu `impact-stage-6b.md` → `~/Desktop/Prompty Cursor Coparentes/archiwum-6b/`).
- Commits on `main` / `mobile/main` not in `rebrand/integration`: **0** (both are ancestors). SYNC **not** required.
- Input files verified: brand book v2.0 (line 1 „Teal opiekuńczy”, line 3 „Version 2.0 · 30 Nov 2026”); PDF `pulpit-rodzica-teal-wersja-7.pdf`; logos `logo_znak.svg` / `logo_poziome.svg`.

---

## 2. ALLOWED LIST (Turn B — only these)

| Path | Action |
|---|---|
| `docs/rebrand/coparentes-brand-guidelines.md` | Replace with v2.0 content + append §14 Decisions log (TD1–TD6 + still-valid C* from v1; mark superseded) |
| `docs/rebrand/coparentes-brand-guidelines-v1-paleta-F.md` | Rename/move current v1.0 here |
| `docs/rebrand/teal-progress.md` | **Create** — one line per T1–T7 |
| `docs/rebrand/impact-teal-1.md` | This report (already created in Turn A) |
| `.cursor/rules/brand.mdc` | Rewrite for v2.0 (do **not** touch `safety.mdc`) |
| `lib/theme/brand_tokens.dart` | TOKEN MAP value changes + new tokens; keep all old names; doc-comment „palette-F alias → …” |
| `lib/theme/app_theme.dart` | **Only** if/where it hard-codes palette-F hexes in the light path (Turn A: light path uses tokens; dark-theme navy hexes are **not** palette F — leave unless GO says otherwise) |
| `lib/features/finance/widgets/split_overview_card.dart` | **Added at GO T1:** line 55 text colour `parentB` → `BrandTokens.ink` (avoid invisible `#D7F7F3` text) |
| `test/theme/brand_tokens_test.dart` | Update hex / contrast assertions to Teal values (required or test goes red) |
| `test/theme/brand_tokens_contrast_test.dart` | **Create** — every pair from book §4 vs real token constants |
| `test/theme/app_theme_stage_1b_test.dart` | Update assertions only if they hard-code old hex / fail after token remap |
| `test/goldens/**/*.png` (84 files) | Regenerate via `--update-goldens` for all existing golden tests |
| Golden test drivers under `test/goldens/*.dart` | Touch **only** if a driver hard-codes an F hex (Turn A: none found beyond `BrandTokens.*`) |

**Out of scope / violation if touched:** any screen layout, providers, models, routes, keys, analytics, backend, `web/**`, `netlify.toml`, `main`, settings layout (TD1 / 6b), logo asset swap (T3), calendar/finance colour getters (T5), child stones (T6).

---

## 3. Symbols to change (LIVE only)

### 3.1 `BrandTokens` colour / spacing fields (LIVE: `lib/theme/brand_tokens.dart`)

| Symbol | Old → New (TOKEN MAP) | Usages (approx.) |
|---|---|---|
| `bg` | F5EEE4 → FBF9F7 | Theme scaffold + screens via ThemeData |
| `paper` | FFFCF6 → FBF9F7 | Inputs / cards |
| `creamLight` | F7EEE0 → FBF9F7 | on-brand text alias; many `foregroundColor` |
| `cream` | EAD2B0 → D7F7F3 | Child stone calendar fill, fills |
| `olive` | 3B3F21 → 1D1B17 | **~101** refs — text, fills, **borders** (see §4) |
| `ink` | 2A2D16 → 1D1B17 | Body text |
| `muted` | 4F5240 → 393630 | Secondary text |
| `hair` | DDDFCB → 7AE6D8 | Hairlines → `--line` |
| `action` | 963417 → 115A51 | Primary CTA |
| `actionFg` | F7EEE0 → FBF9F7 | on-brand |
| `acqua` | 628981 → 198779 | success alias |
| `parentA` | 3F6A62 → 115A51 | Parent A |
| `parentASoft` | BFD5D0 → 7AE6D8 | Parent A day |
| `parentB` | A8C6C0 → D7F7F3 | Parent B (**text risk** — §5) |
| `parentBSoft` | E7EFEC → D7F7F3 | Soft B |
| `solace` | CF893A → 7AE6D8 | Decorative lines only after remap |
| `solaceSoft` | F3DDB8 → FBF9F7 | Pending tag bg |
| `warn` | 7A4A12 → 993002 | Waiting-for-you |
| `rejectSoft` | EFD5C8 → FBF9F7 | Rejected tag bg |
| `gold` | 7A5A2E → 393630 | → muted |
| `plus` | 2F5A52 → 115A51 | → brand |
| `onColor` | 14160A → 1D1B17 | → ink |
| `headerParentA` | BDD2CD → D7F7F3 | **TEMPORARY** until T3 |
| `headerParentB` | E6C3B2 → D7F7F3 | → card |
| `BorderSide line` | color olive → color `#7AE6D8` | 6 call sites (auth, theme, banners) |
| `gutter` | 16 stays in T1 (→ 20 in T2) | |

**New tokens to add (same file):** `card`, Color for `--line` (see Q1 `lineColor`), `brand`, `onBrand`, `onBrand2`, `rowHair`, `success`, `error` `#A12106`, `accent` `#F97154`, `darkGround` / `darkText` / `darkText2` / `darkLine`, DATA palette (`dataSchool`…`childBoth`), `radiusTile` 10, `radiusPill` 16, `tabHeight` 56. Old F names kept with doc comment `palette-F alias → <new>`.

### 3.2 Callers (no logic change — values flow through tokens)

Heavy LIVE consumers (from `rg` counts): `app_theme.dart` (148), `finance_screen.dart` (91), `role_selection_screen.dart` (65), `child_dashboard.dart` (57), calendar widgets, `dashboard_home.dart`, goldens via Theme. Inventory LIVE paths per `docs/rebrand/inventory.md` — no DEAD wrappers edited.

### 3.3 Tests asserting hex

- `test/theme/brand_tokens_test.dart` — **must** update every expected hex + §4 F pairs (or retire F pairs in favour of new contrast file).
- `test/theme/app_theme_stage_1b_test.dart` — compares to `BrandTokens.*` symbols (mostly OK); verify after remap.
- New: `test/theme/brand_tokens_contrast_test.dart` — book §4 pairs against **token constants** (not raw hex literals alone).

---

## 4. T1 extra audit — `olive` as LINE / BORDER

After T1, `olive` = `#1D1B17` (ink). Every border/divider using `olive` becomes a near-black 1–2 px rule (heavier than current olive-on-cream).

**Confirmed LINE/BORDER/DIVIDER sites (LIVE):**

| File | Lines (approx.) | Kind |
|---|---|---|
| `lib/theme/brand_tokens.dart` | `BorderSide line` (today color: olive) | → remapped to `#7AE6D8` per TOKEN MAP |
| `lib/theme/app_theme.dart` | outline, input `borderSide` olive 1.5 | outline / fields |
| `lib/features/finance/finance_screen.dart` | Dividers + `Border.all` | separators |
| `lib/features/finance/widgets/expense_detail_view.dart` | Divider | |
| `lib/features/finance/widgets/add_expense_sheet.dart` | Border.all / side | forms |
| `lib/features/finance/widgets/expense_split_selector.dart` | Border.all | |
| `lib/features/finance/widgets/dispute_expense_sheet.dart` | borderSide | |
| `lib/features/finance/widgets/period_chip.dart` | side | |
| `lib/features/calendar/widgets/selected_day_card.dart` | Border.all | |
| `lib/features/calendar/widgets/schedule_setup_banner.dart` | Border.all | |
| `lib/features/calendar/widgets/pending_schedule_banner.dart` | Border.all | |
| `lib/features/child/child_dashboard.dart` | Divider, borderSide, Border.all checkbox | |
| `lib/screens/auth/role_selection_screen.dart` | Border.all / side / borderSide | |
| `lib/widgets/registration_consent_panel.dart` | BorderSide checkbox | |
| `lib/widgets/google_style_month_calendar.dart` | Border.all width 2 | today/selection |
| `lib/widgets/booking_style_calendar_picker.dart` | Border.all | |
| `lib/widgets/mini_calendar_date_sheet.dart` | Border.all | |

**Mitigation in T1:** only remapping `BrandTokens.line` (BorderSide) to teal `#7AE6D8`. Raw `Border.all(color: olive)` stays ink until later stages restyle forms (T5) / calendar (T5). **Accept as known visual debt**; do not mass-replace call sites in T1 (would expand ALLOWED LIST).

---

## 5. T1 extra audit — `headerParentA/B`, `cream`, `parentB`, `solace` as TEXT colour

| Token | Used as text/icon? | After T1 | Contrast risk |
|---|---|---|---|
| `headerParentA` / `headerParentB` | **Fill only** (dashboard header, date chip bg in `dashboard_upcoming_section`) — text uses `ink` / `parentA` | Both fills → `#D7F7F3` | OK for fills; Parent A header loses green tint until T3 |
| `cream` | **No text usages found** (`rg` empty for cream-as-text). Fills: child calendar stone, etc. | → `#D7F7F3` | OK as fill |
| `creamLight` | Many `foregroundColor` / on-dark labels | → `#FBF9F7` (= `--on-brand`) | OK on brand/dark; **bad** if ever on `--bg` (same colour) — current call sites are on-dark |
| `parentB` as **TEXT** | **`split_overview_card.dart:55`** `BrandText.small.copyWith(color: BrandTokens.parentB)` | → `#D7F7F3` on `#FBF9F7` | **FAIL** (~1.1:1). Dot/legend fills OK |
| `parentB` as fill/legend | calendar legend, finance bars, `_DotLegend` | → card teal | OK (with ring needed later for dots on bg — T5) |
| `solace` | Decorative line + icon in `dashboard_home` `_LogoHorizon`; icon in `child_chip`; `decorationColor` underlines in `parent_tab_scaffold` / `app_theme` | → `#7AE6D8` | OK as line/decoration; **not** OK as body text (book: lines only). No body-text solace found |

---

## 6. Text-on-fill pairs from book §4 that the app actually uses today

Pairs from v2 §4 that map to **current** token roles in the running UI:

| §4 pair | App usage today | T1 token mapping |
|---|---|---|
| ink on bg | Body / Theme `onSurface` | ink + bg ✓ |
| muted on bg | Meta lines | muted + bg ✓ |
| brand on bg | Links / action text (via `action`) | action → brand ✓ |
| warn on bg | Waiting meta (partial) | warn ✓ |
| on-brand on brand | Primary button labels (`actionFg` on `action`) | ✓ |
| ink on card | Text on parentB / cream fills | parentB/cream → card ✓ |
| brand on card | Active bits on soft fills | ✓ |
| ink on line (Parent A day) | Calendar day cells using soft fills | parentASoft → line `#7AE6D8` ✓ (T5 verifies calendar) |
| coral text on light | **Must not** — coral only logo/Czat stone | accent added; unused as text in T1 |
| success on bg | Large/graphics only | acqua → success; existing small-text acqua usages need watch in T7 |

New contrast test will assert **all** §4 rows against token constants.

---

## 7. Web impact

- Work stays on `rebrand/teal-1` → PR into `rebrand/integration` only.
- **No** push/merge/tag to `main`; **no** edits to `netlify.toml`, `web/**`, `scripts/netlify-build.sh`.
- Shared Flutter tokens **will** change colours for any web build that somehow used this branch — production Netlify builds `main`, which is untouched. C18: web adopts rebrand later under its own plan.
- Backend: **not touched**. No Railway.

---

## 8. Dependent tabs / features

| Area | T1 effect |
|---|---|
| Start / dashboard | Colours only; header tints both light teal until T3 |
| Czat | Theme colours only (C13 later) |
| Kalendarz | Day fills / borders darker olive→ink; event-type hexes unchanged until T5 (TD2) |
| Finanse | Colours; **parentB label contrast fail** until fixed later; maths untouched |
| Dokumenty / Eksport | Theme only |
| Dziecko | Olive grass/bg stays olive token→ink dark; stones still F fills until T6 |
| Ustawienia | Token recolour only (TD1 — no layout) |
| Login / register / onboarding | Theme / token colours |
| Demo / seed | Unchanged data |
| Offline / E2E / push / analytics | Untouched |
| English overlay | Untouched |
| Dark theme | Still forced off (TD5 / C8) |

---

## 9. Risk level

**MEDIUM** — wide visual change, zero business logic. Elevated by: olive-border weight, parentB-as-text contrast, 84 golden refreshes.

---

## 10. Tests covering / gaps

**Covering today:**
- `test/theme/brand_tokens_test.dart` — hex + old §4 F pairs
- `test/theme/app_theme_stage_1b_test.dart` — ThemeData wiring
- `test/theme/brand_text_test.dart` — type (T2)
- Goldens stages 1b–7b (84 PNGs) — will all shift colour
- Finance maths tests — must stay identical numbers (T1 should not touch)

**Gaps T1 will fill:**
- `test/theme/brand_tokens_contrast_test.dart` — full book §4 Teal pairs on real tokens
- Update hex expectations in `brand_tokens_test.dart`
- Regenerate all goldens; PR lists every golden and confirms colour-only (no layout drift)

**Pre-existing failures** (`test/known_failures.txt` — do not fix in T1):
1. `test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2`
2. `test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner`

Any **new** failure outside that list = STOP.

---

## 11. Baseline raw summaries (Turn A step 3)

### `flutter analyze`
```
249 issues found. (ran in 6.2s)
```
Exit code 0. No `error •` lines observed in the log; issues are pre-existing info/warnings (deprecated APIs, unnecessary imports, etc.). **Not fixed in T1.**

### `flutter test`
```
00:18 +399 -2: Some tests failed.

Failing tests:
  /Users/kingastaszewska/Desktop/Coparentes-App-vol-2-main/test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  /Users/kingastaszewska/Desktop/Coparentes-App-vol-2-main/test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```
Matches `test/known_failures.txt` exactly. Backend `npm test`: **NOT RUN** (backend not in T1 scope).

---

## 12. Open questions / notes for later stages

- T3: dark header Parent A + logo tile + original SVG assets.
- T5: forms borders → brand; status tags; TD2 calendar getters; TD6 DATA colours if confirmed.
- T6: child stone teal palette.
- T7: sweep leftover F hexes in Czat / Dokumenty / cookie / Ustawienia.
- C9 (bottom tabs „Dokumenty”) vs Teal book §8.2 („Dziecko”): resolved in T4 per Teal prompt — not T1.
- Naming: `BrandTokens.line` BorderSide vs Color `--line` → Kinga Q1.

---

## 13. Turn B plan (after `GO T1`)

1. Create branch `rebrand/teal-1` from latest `rebrand/integration`.
2. Tag `pre-teal-1` on integration head (rollback) before asking for merge.
3. Docs rename + v2 + §14; `teal-progress.md`; `brand.mdc`.
4. `brand_tokens.dart` TOKEN MAP + new tokens; wire `BorderSide line` to teal line colour.
5. Contrast test + update `brand_tokens_test.dart`.
6. `flutter test --update-goldens` for all golden suites; verify no overflow/layout drift.
7. `flutter analyze` / `flutter test`; open PR → `rebrand/integration`.
8. STOP with `WAITING FOR KINGA: MERGE OK T1`.
