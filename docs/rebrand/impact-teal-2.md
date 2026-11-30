# Impact report — Teal T2 (typography & spacing)

**Branch (Turn B):** `rebrand/teal-2` from `rebrand/integration` @ `c326db83`  
**Date:** 30 Nov 2026  
**Turn:** A (analysis only)  
**Source:** brand book v2.0 §5, §6; `docs/rebrand/teal-progress.md`; T1 merged (PR #26)

---

## PODSUMOWANIE DLA KINGI

1. **Co się zmieni dla użytkownika:** teksty w aplikacji rodzica przejdą na 5 rozmiarów (13/15/17/22/34). Duże nagłówki i salda będą mniejsze niż dziś (np. saldo ~89→34). Newsreader tylko w jednej „hero” linii na ekran; reszta Hanken. Boczny margines 16→20.
2. **Ryzyko:** ŚREDNIE (duża zmiana czytelności / złamań wierszy; zero logiki).
3. **Co może pójść nie tak:** overflow przy textScale 2.0 na Start / Finanse / Kalendarz; ekrany z hardcodowanym 10–12 px (Czat, Dokumenty, część kart) zostaną małe, jeśli ich nie ruszamy.
4. **Zapobieganie:** mapowanie starych `BrandText.*` → nowe rozmiary (nazwy zostają); goldeny 360/390/430 + 1.3/2.0; overflow = fix przed PR; child stones (§9) bez zmiany w T2.
5. **Pytania do Kingi:**
   1. OK zachować nazwy `BrandText.displayXl` / `h2` / `small` itd. jako aliasy do pięciu tokenów `hero`/`l`/`m`/`s`/`xs` (jak tokeny w T1)?
   2. `BrandTokens.space2` (2 px) — jest w 5 miejscach. Book: tylko 4/8/12/16/24/32/48. Mapować `space2`→`4` w tokenie, czy dodać te 5 plików do ALLOWED LIST i zamienić na `space4`?
   3. Hardcodowane `fontSize` 10–12 poza `BrandText` (Czat, Dokumenty, `expense_card`, Settings, auth) — **zostawić na T7**, czy rozszerzyć T2?
   4. Ekrany dziecka używające `BrandText.body/small` (nie kamienie) — stosować skalę rodzica, czy wyjątek?
   5. `app_theme.dart` nadal ustawia `DMSans` w `TextTheme` — w T2 przełączyć na Hanken/Newsreader wg mapy?

---

## 1. Git baseline

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `rebrand/integration` (HEAD, clean) | `c326db83edf041fcbed3be0af6c9c04dd64727d9` | 2026-11-30 22:21 +0100 | Merge PR #26 teal-1 |
| `main` (`origin/main`, also `tags/pre-rebrand`) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13 +0100 | Merge PR #7 f2b-on-f3 |
| `mobile/main` | `104250bb…` (same tip) | 2026-11-22 | same |

- Working tree: **clean**
- Commits on `main` / `mobile/main` not in integration: **0** — SYNC not required
- T1: merged green CI; tag `pre-teal-1` retained

---

## 2. ALLOWED LIST (Turn B)

| Path | Action |
|---|---|
| `lib/theme/brand_text.dart` | Five-size scale + Newsreader only on `hero`; palette-F aliases; `BrandTextChild` freeze |
| `lib/theme/brand_tokens.dart` | `gutter` 16→20; deprecate `space2` (value unchanged) |
| `lib/theme/app_theme.dart` | Light `TextTheme` + nav/chip/tab labels → BrandText; fontFamily → Hanken (DM Sans stays in pubspec) |
| `lib/features/finance/widgets/add_expense_sheet.dart` | `space2` → `space4` |
| `lib/features/parent/widgets/message_thread_preview.dart` | `space2` → `space4` |
| `lib/features/parent/widgets/dashboard_upcoming_section.dart` | `space2` → `space4` |
| `lib/features/parent/widgets/stat_card.dart` | `space2` → `space4` |
| `lib/features/parent/widgets/dashboard_nav_row.dart` | `space2` → `space4` |
| `lib/features/child/child_dashboard.dart` | `BrandText` → `BrandTextChild` (visual freeze) |
| `lib/features/child/widgets/child_destination_header.dart` | `BrandText` → `BrandTextChild` |
| `lib/features/child/screens/child_calendar_header.dart` | `BrandText` → `BrandTextChild` |
| `test/theme/brand_text_test.dart` | Five-size + BrandTextChild assertions |
| `test/theme/brand_tokens_test.dart` | gutter 20; space2 deprecated ignore |
| `docs/rebrand/impact-teal-2.md` | This report |
| `docs/rebrand/teal-progress.md` | T1 merged; T2 PR |
| `test/goldens/**` | update-goldens (all suites; space4 visible on Start + add-expense) |

**Out of scope:** child stone sizes (unchanged), Czat/Dokumenty hardcoded 10–12 (stages 10/11 + T7 list), Settings layout (TD1), T3–T6, backend, web/`main`.

---

## 3. Mapping table — existing `BrandText` → Teal §5

Book tokens: **hero** 34 Newsreader 500 · **l** 22 Hanken 600 · **m** 17 Hanken 500 · **s** 15 Hanken 400 (urgent/buttons 600) · **xs** 13 Hanken 600 (tabs 500 / active 700).

| Existing getter | Today | → New token | New size / family / weight | Call sites (lib, approx.) |
|---|---|---|---|---|
| `displayXl` | 89 NR 500 | **hero** | 34 NR 500 tabular | 2 (finance balance, expense detail) |
| `display` | 41 NR 600 | **hero** | 34 NR 500 | 1 (`dashboard_home` day sentence) |
| `amountL` | 54 NR 500 | **hero** | 34 NR 500 tabular | 3 (finance) |
| `h1` | 40 NR 500 | **l** | 22 HK 600 | 1 (expense detail) |
| `h2` | 30 NR 500 | **l** | 22 HK 600 | 16 (titles / sections) |
| `dateL` | 30 NR 400 | **l** | 22 HK 600 | 2 (finance date headers) |
| `navItem` | 26 NR 600 | **l** | 22 HK 600 | 1 (`dashboard_nav_row`) |
| `item` | 19 NR 500 | **m** | 17 HK 500 | 18 (lists / rows) |
| `body` | 15 HK 400 | **s** | 15 HK 400 | 24 |
| `bodyStrong` | 15 HK 600 | **s** (strong) | 15 HK 600 | 27 |
| `button` | 15 HK 600 | **s** (button) | 15 HK 600 | 9 |
| `small` | 12.75 HK 400 | **s** | 15 HK 400 | 61 (meta — grows +2.25) |
| `eyebrow` | 11.25 HK 700 | **xs** | 13 HK 600, tracking 0.12em | 16 |
| `tag` | 10.25 HK 600 | **xs** | 13 HK 600, tracking 0.06em→~0.04–0.06 | 13 |
| `tab` | 12.5 HK 500 | **xs** | 13 HK 500 | 0 direct (theme / bottom bar) |
| `tabActive` | 12.5 HK 700 | **xs** | 13 HK 700 | 1 (`month_week_toggle`) |

**New explicit getters (proposed):** `hero`, `l`, `m`, `s`, `xs` (+ `sStrong` / keep `bodyStrong`/`button`/`tab`/`tabActive` as role aliases). Old names kept, values remapped — no mass call-site renames.

**Newsreader rule:** only `hero` (and aliases `display` / `displayXl` / `amountL`) stay Newsreader. All former NR styles that map to `l`/`m` become Hanken.

---

## 4. Symbols / usages (LIVE)

### 4.1 `BrandText` — LIVE file `lib/theme/brand_text.dart`

Usages: see counts above (~195 call sites across parent/finance/calendar/auth/settings/child list UI). Tests: `test/theme/brand_text_test.dart`.

### 4.2 `BrandTokens.gutter`

Today `16`; T2 → `20`. Usages include `finance_screen`, `dashboard_home`, `dashboard_upcoming_section`, `dashboard_nav_row`, `week_view`, banners — all pick up new gutter via token (no per-file edit unless hardcoded 16).

### 4.3 `BrandTokens.space2`

Real call sites (not `space24`):

| File | Line | Role |
|---|---|---|
| `lib/features/finance/widgets/add_expense_sheet.dart` | 694 | tight gap |
| `lib/features/parent/widgets/message_thread_preview.dart` | 87 | title/meta |
| `lib/features/parent/widgets/dashboard_upcoming_section.dart` | 147 | title/meta (book wants 4) |
| `lib/features/parent/widgets/stat_card.dart` | 49 | tight gap |
| `lib/features/parent/widgets/dashboard_nav_row.dart` | 67 | title/meta |

### 4.4 `AppTheme` TextTheme

`lib/theme/app_theme.dart` light `textTheme` still **DMSans** with sizes 30/26/24/18/16/14/12 — outside five-size scale. Dark theme similar. T2: remap light TextTheme to Hanken (+ hero where appropriate); dark left alone (forced off, TD5) unless needed for consistency.

Also hardcoded `fontSize: 12.5` in bottom-nav / chip themes in same file (~lines 243–338) → map to xs 13.

### 4.5 Child panel

- `child_stone.dart`: label **35**, hint **17** (book §9: 34 / 17) — **do not change in T2**.
- Other child screens use `BrandText` — inherit parent remap unless Q4 exempts.

---

## 5. Web impact

- Branch `rebrand/teal-2` → PR into `rebrand/integration` only.
- No `main` / Netlify / `web/**`.
- Shared Flutter: production web stays on `main` (untouched).

---

## 6. Dependent tabs / features

| Area | T2 effect |
|---|---|
| Start | Hero 41→34; navItem 26→22 HK; meta small→15; gutter 20 — **golden overflow risk** |
| Czat | Mostly ThemeData / hardcoded 11 — little BrandText; leftover small type → T7 |
| Kalendarz | h2/titles → l; tags → xs; **golden overflow risk** |
| Finanse | displayXl/amountL → 34; **golden overflow risk**; maths untouched |
| Dokumenty / Eksport | Hardcoded 10–12 remain (T7) |
| Dziecko hub stones | Unchanged sizes |
| Ustawienia | Token/type via BrandText only (TD1 — no layout) |
| Login / onboarding | h2→l, buttons stay 15; some hardcoded 11–12 remain |
| Demo / E2E / analytics | Untouched |

---

## 7. Risk

**MEDIUM** — widespread text metrics; hero shrink is intentional; overflow at textScale 2.0 is the main failure mode.

---

## 8. Tests / gaps

**Covering:** `test/theme/brand_text_test.dart`; goldens stage_2 / 3 / 4 / 5* / 7b; finance maths tests (must stay same numbers).

**T2 fills:** update `brand_text_test`; regenerate goldens for changed screens; add/adjust golden variants if overflow found (fix layout only if overflow — ask if extra files needed).

**Pre-existing failures** (`known_failures.txt`):

1. `recovery_code_onboarding_test.dart: registerWorkspace…`
2. `cookie_consent_controller_test.dart: first visit shows collapsed banner`

---

## 9. Baseline raw summaries

### `flutter analyze`
```
249 issues found. (ran in 3.3s)
```
Exit 0. Same ballpark as T1 post-merge.

### `flutter test`
```
00:20 +399 -2: Some tests failed.

Failing tests:
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```
Backend: **NOT RUN** (not in scope).

---

## 10. Turn B plan (after `GO T2`)

1. Branch `rebrand/teal-2` from `c326db83`; tag `pre-teal-2`.
2. Implement five-size `BrandText` + aliases; gutter 20; TextTheme remap.
3. Resolve Q2/Q3 per Kinga answers.
4. Update tests; update-goldens; fix any overflow on Start / Finanse / Kalendarz.
5. analyze + test; PR → integration; STOP for `MERGE OK T2`.
