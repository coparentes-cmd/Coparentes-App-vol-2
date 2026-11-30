# Impact report — Teal T4 (bottom bar §8.2)

**Branch (Turn B, after GO):** `rebrand/teal-4` from `rebrand/integration` @ `c81756b6`  
**Date:** 30 Nov 2026  
**Turn:** B (coded; awaiting MERGE OK T4)  
**Source:** brand book v2.0 §8.2, §7 (radius-pill 16), TD9; `docs/rebrand/teal-progress.md`

---

## PODSUMOWANIE DLA KINGI

1. **Co się zmieniło:** telefon — własny pasek ikona+słowo, aktywna ikona na pill `#D7F7F3` r16; Dokumenty zostają; Dziecko odłożone (TD9 → etap 11).
2. **Ryzyko:** ŚREDNIE (UI nawigacji; indeksy bez zmian).
3. **Co mogło pójść nie tak:** badge Czat; inset compose; rail kolory; goldeny stage_1b.
4. **Zapobieganie:** te same indeksy/`onTap`; widget test tap → IndexedStack; Semantics selected.
5. **GO answers:** (1)(b) Dokumenty + restyle (2) N/A (3) ikona+słowo (4) custom bar (5) phone only; rail = token colors (6) Eksporty za flagą.

---

## 1. Git baseline

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `rebrand/integration` (HEAD, clean before impact) | `c81756b64163498c84809afd25366e7c589f42d4` | 2026-11-30 23:03 +0100 | Merge PR #28 teal-3 |
| `main` / `mobile/main` | `104250bb…` | 2026-11-22 | f2b-on-f3 |

- Working tree before this report: **clean**
- SYNC: **0** commits of main/mobile missing from integration — OK
- T3: merged, CI green

---

## 2. ALLOWED LIST (Turn B)

| Path | Action |
|---|---|
| `lib/features/parent/parent_dashboard.dart` | Wire `ParentBottomNavBar`; rail token colours only |
| `lib/widgets/parent_bottom_nav_bar.dart` | **New** custom phone bar (icons + labels + pill) |
| `lib/widgets/floating_bottom_nav_shell.dart` | Top border `--line`; keep inset contract |
| `docs/rebrand/coparentes-brand-guidelines.md` | TD9 + C9 note (Dokumenty until stage 11) |
| `test/features/parent/parent_bottom_nav_test.dart` | Tap → same indexes |
| `test/goldens/stage_1b_*` | nav_shell with new bar |
| `docs/rebrand/impact-teal-4.md` | This report |
| `docs/rebrand/teal-progress.md` | T4 PR |

**Out of scope:** child hub stones (T6), calendar/finance DATA (T5), Czat/Dokumenty deep restyle (C13), providers, backend, web/`main`, F3 Stripe, tab „Dziecko” (TD9).

---

## 3. Symbols & usages (LIVE)

### 3.1 LIVE parent shell — `lib/features/parent/parent_dashboard.dart`

| Today | Book §8.2 target |
|---|---|
| Tabs: Start, Czat, Kalendarz, Finanse, **Dokumenty** (+ Eksporty flag) | Start, Czat, Kalendarz, Finanse, **Dziecko** |
| Icon-only Material BNB | Icon 24 + label `xs`; item ≥56 px tall; 1/5 width |
| Active: filled Material icon + `AppTints.tealFg` | Filled icon `--brand` on `--card` pill r16; label 700 `--brand` |
| Inactive: outline + `textHint` | Stroke ~1.6 + label 500 `--muted` |
| Hard indexes: 0 Start, 1 Czat, 2 Cal, 3 Fin, 4 Docs | Must stay stable **or** update every `_navigateToTab(n)` / back handler |
| Unread badge on Czat | Keep |
| `FloatingBottomNavShell` paper + hairline | Keep; maybe top `--line` per book |

Callers of `_navigateToTab` / open helpers: Start dashboard rows, schedule reject → chat, etc. — **do not break**.

DEAD wrapper: `lib/screens/dashboard/parent_dashboard.dart` — do not edit.

### 3.2 `FloatingBottomNavShell`

Used by parent phone shell + stage_1b goldens. `contentBottomInset` used for compose clearance — preserve.

### 3.3 Theme

`AppTheme` still has NavigationBar solace-underline (old C9). Parent phone path overrides with local `Theme` + `AppTints` (legacy). T4 should route colours through `BrandTokens` only.

---

## 4. Web impact

Same Flutter codebase builds web. Bottom bar / rail changes appear on web parent too on this branch — **not** on `main`/Netlify until sync. No `web/**` / `netlify.toml` edits. Risk: web rail if Q5=yes.

---

## 5. Dependent features

| Area | Risk |
|---|---|
| Start | Deep-links to tabs by index |
| Czat | Index 1 + unread badge |
| Kalendarz / Finanse | Indexes 2 / 3 |
| Dokumenty | **HIGH** if removed from bar without new entry |
| Eksporty | Flag tab |
| Child login / settings add-child | Target of possible „Dziecko” tab |
| Demo / offline / E2E | Untouched if indexes preserved |
| Analytics event names | Do not rename |

---

## 6. Risk

**MEDIUM** if visual-only (Q1=b). **HIGH-leaning MEDIUM** if tab list changes (indexes + Dokumenty reachability).

---

## 7. Tests / gaps

**Covering:** `stage_1b` nav_shell goldens; `tab_history_stack_test`; dashboard nav callbacks (Start); messaging compose inset via `contentBottomInset`.

**T4 fills:** goldens with labels + active pill; widget test unread badge still visible; if tab rename — assertion list in PR.

**Pre-existing:** recovery_code_onboarding; cookie_consent_controller.

---

## 8. Turn B results (raw)

### `flutter analyze` (T4 lib files)
```
Analyzing 3 items...
No issues found! (ran in 3.4s)
```

### `flutter test`
```
00:19 +403 -2: Some tests failed.
Failing tests:
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```
Pre-existing only. New `parent_bottom_nav_test` green. Goldens stage_1b updated.

Screenshots: **NOT RUN** (Desktop codesign). Backend: **NOT RUN**.

---

## 9. Done (GO T4)

1. Branch `rebrand/teal-4`; tag `pre-teal-4` @ `c81756b`.
2. Custom phone bar; Dokumenty kept; TD9 (Dziecko → stage 11). Note: user asked „TD7” but TD7 already = `lineColor` — logged as **TD9**.
3. Rail: BrandTokens colours only.
4. PR → `rebrand/integration`; **WAITING MERGE OK T4**.
