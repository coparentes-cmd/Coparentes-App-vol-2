# Impact report — Teal T3 (parent dashboard v7 + logo)

**Branch (Turn B):** `rebrand/teal-3` from `rebrand/integration` @ `68d13a1a`  
**Date:** 30 Nov 2026  
**Turn:** B (coded; awaiting MERGE OK T3)  
**Source:** brand book v2.0 §2, §3.3, §6, §8.3; PDF „Pulpit rodzica · wersja 7”; `docs/rebrand/teal-progress.md`

---

## PODSUMOWANIE DLA KINGI

1. **Co się zmieniło:** Start jak v7 — nagłówek ciemny/jasny, eyebrow tylko „DZIŚ”, zębatka 24/44, logo-tile, menu bez 01–04, dwie linie przekazania; oryginalne logo bez cream pill.
2. **Ryzyko:** ŚREDNIE (layout + assety; zero API).
3. **Co mogło pójść nie tak:** kontrast dark header; logo na auth bez pigułki; druga linia bez miejsca/kto — pomijana częściowo/całkowicie.
4. **Zapobieganie:** te same route/callbacki; goldeny 1c/2/6/7; `headerParentA` = `#115A51` (TD8 zamknięte).
5. **GO answers zastosowane:** (1) tylko DZIŚ (2) imię usunięte, gear zostaje (3) logo z Desktop + PNG 1x/2x/3x (4) pill usunięty; tile Start + child grass `#D7F7F3` r10 (5) `{miejsce} · {kto}` z istniejących danych.

---

## 1. Git baseline

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `rebrand/integration` (HEAD, clean) | `68d13a1a1c47e63c7d32a60fcef9f52ea236661b` | 2026-11-30 22:36 +0100 | Merge PR #27 teal-2 |
| `main` / `mobile/main` | `104250bb…` | 2026-11-22 | f2b-on-f3 |

- Working tree: **clean** (tylko ten impact po Turn A)
- SYNC: **0** commits behind — OK
- T2: merged, CI was green; tag `pre-teal-2` retained

---

## 2. ALLOWED LIST (Turn B)

| Path | Action |
|---|---|
| `lib/features/parent/widgets/dashboard_home.dart` | Header v7 (dark/light), logo tile, handover 2 lines, menu bez 01–04, padding |
| `lib/features/parent/widgets/dashboard_nav_row.dart` | Usunąć numery / accent bar; title `l`, meta warn/muted; arrow |
| `lib/features/parent/widgets/dashboard_upcoming_section.dart` | 64 px date col, `30 LIS`, row-hair, „Wszystkie →” brand |
| `lib/features/parent/widgets/dashboard_start_labels.dart` | Eyebrow / handover label helpers (presentation strings only) |
| `lib/features/parent/widgets/next_handover_bar.dart` | Dwie linie per §6 / §8.3 (lub merge into dashboard_home) |
| `lib/widgets/brand_widgets.dart` | `BrandLogo`: original colours, **no cream pill**; optional tile API for dashboard |
| `lib/theme/brand_tokens.dart` | `headerParentA` → `#115A51` (dark header; end TD8 temporary light) |
| `lib/widgets/parent_tab_scaffold.dart` | **CI fix:** default `headerColor` → `headerParentB` (light). Dark `headerParentA` is Start-only; Finanse/Czat must not inherit dark. |
| `assets/branding/logo_znak.svg` / `.png` (+ 2.0x/3.0x if present) | Replace with Desktop originals (same names) |
| `assets/branding/logo_poziome.svg` / `.png` (+ scales) | Same |
| `test/features/parent/dashboard_home_nav_test.dart` | Assertions only if strings/layout keys change |
| `test/features/parent/dashboard_start_labels_test.dart` | Eyebrow DZIŚ-only + placeWho helpers |
| `test/theme/brand_tokens_test.dart` | `headerParentA` = brand |
| `test/goldens/stage_1c_*` + PNGs | Logo without pill → tile goldens |
| `test/goldens/stage_2_*` + PNGs | Start A/B + variants |
| `test/goldens/stage_6_*` | Auth shells (logo asset) |
| `lib/features/child/child_dashboard.dart` | **GO Q4:** grass → `BrandLogoTile` `#D7F7F3` r10 (not cream pill) |
| `test/goldens/stage_7_*` | Child hub after tile |
| `docs/rebrand/impact-teal-3.md` | This report |
| `docs/rebrand/teal-progress.md` | T3 PR |

**Out of scope:** bottom bar icons (T4), calendar/finance colour getters (T5), child stones (T6), Czat/Dokumenty, Settings layout (TD1), providers/routes/tab indexes, backend, web/`main`.

### Logo call sites (inventory for PR)

| Place | Widget | Background | Chrome |
|---|---|---|---|
| Login / role selection | `BrandLogo` | `BrandTokens.bg` | none (no tile) |
| Consent registration | `BrandLogo` | light | none |
| OTP verification | `BrandLogo` | light | none |
| Invite partner | `BrandLogo` | light | none |
| Post-register add child | `BrandLogo` | light | none |
| Paywall | `BrandLogo` | light | none |
| Start header | `BrandLogoTile` | dark `#115A51` or light card | tile `card` or `bg`, r10 |
| Child hub (grass) | `BrandLogoTile` | dark grass photo | tile `#D7F7F3` (`BrandTokens.card`), r10 |

---

## 3. Symbols & usages (LIVE)

### 3.1 Dashboard (LIVE: `lib/features/parent/widgets/dashboard_*.dart`)

| Symbol | Today | T3 target |
|---|---|---|
| `headerTint` via `headerParentA/B` | Both `#D7F7F3` (T1 temp) | A: `#115A51` + on-brand text; B: `#D7F7F3` + ink + 2 px brand bottom |
| `dashboardEyebrowLabel` | `DZIŚ · SOBOTA dd.mm` | Q1 |
| `dashboardCustodyHeading` / `BrandText.display`→hero | Hero sentence | Keep data; style hero + colour by header state |
| `NextHandoverBar` | 1 line + 8 px accent dot | 2 lines; 80 px right pad for logo tile |
| `_LogoHorizon` | 36 px + solace line + PNG | **Remove**; logo tile 46×46 BR |
| `DashboardNavRow.number` | `01`–`04` | Remove UI (param optional/deprecated) |
| `DashboardNavRow` accent strip | 3 px colour | Remove (book: lines/whitespace) |
| Meta emphasize colour | `BrandTokens.action` | `BrandTokens.warn` @ 600 |
| `DashboardUpcomingSection` date chip | 44×44 filled tint | 64 px col, plain `xs` date, no fill badge |
| Routes/`onOpen*` | Unchanged | Unchanged |

Callers: only `DashboardHome` → `ParentDashboard` tab Start. Tests: `test/features/parent/dashboard_home_nav_test.dart`, goldens stage_2.

### 3.2 `BrandLogo` (`lib/widgets/brand_widgets.dart`)

Usages (LIVE):

| File | Notes |
|---|---|
| `role_selection_screen.dart` | may pass `onDarkBackground` |
| `consent_registration_screen.dart` | |
| `invite_partner_screen.dart` | |
| `post_register_add_child_screen.dart` | |
| `otp_verification_screen.dart` | |
| `paywall_screen.dart` | |
| Child hub uses raw `logo_znak.png` (not BrandLogo) | Check after asset swap |

Today: cream pill when `onDarkBackground`. TD4 / book §2: **no cream pill**; tile only on dashboard coloured header.

### 3.3 Assets

| Repo file | vs Desktop original |
|---|---|
| `logo_znak.svg` | **Different** checksum |
| `logo_poziome.svg` | **Different** checksum |
| `logo_znak.png` | 6 171 B vs 38 290 B original |

No `flutter_svg` in pubspec — app loads **PNG** via `Image.asset`. T3: replace PNG (+ SVG source files) with originals; keep PNG pipeline unless Kinga OK adding `flutter_svg`.

### 3.4 Tokens

| Token | Change |
|---|---|
| `BrandTokens.headerParentA` | `D7F7F3` → `115A51` (`darkGround` / `brand`) |
| `headerParentB` | stays `card` `#D7F7F3` |
| Contrast test | may need pair for onBrand on headerParentA |

---

## 4. Data gaps (no new fetching)

| Row / line | Data available today? | If missing |
|---|---|---|
| Menu Czat parent unread | `countUnreadMessagesForViewer` | Meta „Brak nowych…” (or omit meta — Q) |
| Menu Kalendarz next event | `upcomingEvents.first` | Meta „Brak nadchodzących” |
| Menu Finanse pending | `pendingCount` / `totalPending` | Meta „Brak do akceptacji” |
| Menu Czat child | last message preview | „Otwórz czat” |
| Handover line 1 date/time | `getNextHandover()` | Hide meta / „Brak zaplanowanego…” |
| Handover line 2 place | `handoverLocation` | Show line 1 only |
| Handover `{who}` | **No dedicated field** | Open question Q5 — derive or omit |

---

## 5. Web impact

- PR only into `rebrand/integration`. Nothing to `main` / Netlify / `web/**`.
- Shared assets change on mobile branch only until future web plan (C18).

---

## 6. Dependent tabs / features

| Area | T3 effect |
|---|---|
| Start | **Primary restyle** (v7) |
| Czat / Kalendarz / Finanse / Dziecko tabs | Unchanged indexes; Start menu still navigates via same callbacks |
| Auth / paywall | Logo without pill — visual check |
| Child hub | Asset swap of `logo_znak.png` if used |
| Ustawienia | Gear kept reachable (Q2); no settings layout change |
| Demo / E2E / analytics | Untouched |

---

## 7. Risk

**MEDIUM** — layout + assets; no business logic. HIGH avoided (no API/models).

---

## 8. Tests / gaps

**Covering:** `dashboard_home_nav_test`, stage_2 goldens (incl. custodian A/B), stage_1c logo goldens, stage_6 auth.

**T3 fills:** update goldens stage_1c (no pill), stage_2 (v7 layout both headers), stage_6 if logo chrome changes; keep nav callback tests green without changing routes.

**Pre-existing failures** (`known_failures.txt`): recovery_code_onboarding; cookie_consent_controller.

---

## 9. Turn B results (raw)

### `flutter analyze` (T3 lib files)
```
Analyzing 7 items...
No issues found! (ran in 2.1s)
```
Full-tree analyze: `249 issues found` (exit 0) — same pre-existing infos/warnings as T1/T2; **0 new** on ALLOWED LIST.

### `flutter test`
```
00:18 +401 -2: Some tests failed.
Failing tests:
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```
Pre-existing only (`test/known_failures.txt`). All T3 unit + goldens green.

### Goldens updated
- `stage_1c`: light logo + `logo_dark_tile_*` (pill PNGs deleted)
- `stage_2`: Start v7 both headers
- `stage_6`: login shells (new logo asset)
- `stage_7`: child hub tile on grass

### Screenshots (`integration_test/screenshots_test.dart`)
**NOT RUN** — Desktop iCloud path codesign risk; golden coverage used instead.

Backend: **NOT RUN** (front-only).

---

## 10. Done (GO T3)

1. Branch `rebrand/teal-3`; tag `pre-teal-3` @ `68d13a1a`.
2. `headerParentA` → `#115A51`; dark/light header; gear 24/44; eyebrow DZIŚ; two handover lines; nav bez 01–04; upcoming 64 px.
3. Logo SVG/PNG from `~/Desktop/AI/00_logo_i_paleta/`; cream pill removed; Start + child grass tiles.
4. Goldens + tests; PR → `rebrand/integration`; **WAITING MERGE OK T3**.
