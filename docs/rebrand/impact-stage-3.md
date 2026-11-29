# Stage 3 — Impact report

**Turn:** B complete (awaiting PR / MERGE OK)  
**Date:** 29 Nov 2026  
**Branch:** `rebrand/stage-3` from `origin/rebrand/integration` (`7702ea6…`)  
**Rollback tag:** `pre-stage-3` → `7702ea6…`  
**Mock-up:** `docs/rebrand/mockups/kalendarz-opieki-F-v3-2.png`  
**LIVE Kalendarz:** `lib/features/calendar/calendar_screen.dart`  
**DEAD wrapper:** `lib/screens/calendar/calendar_screen.dart` (tylko `export` — **nie ruszamy**)

### GO decisions (Kinga)

1. Flow planu opieki: **propose → drugi rodzic akceptuje** (jak dziś); info do czata bez zmian.
2. Przycisk submit wizarda: **`+ Zatwierdź`** (etykieta); nadal wywołuje `proposeSchedule*`.
3. **Widok tygodnia** — tak.
4. Domyślne Turn A: wizard osobny (nie inline); rytmy bez 2-2-3/5/2; `en_overlay` dodany; soft fills + olive today; add w day panel + header.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** Kalendarz F-v3 — soft fills A/B, legenda z liczbą dni, Miesiąc/Tydzień, panel dnia, `+ Zatwierdź` w planie opieki; grafik nadal wymaga zgody drugiego rodzica.
2. **Ryzyko:** **ŚREDNIE** (nowy week UI + szeroki restyl; bez custody/API).
3. **Co mogłoby się zepsuć:** overflow przy dużym textScale (załatane FittedBox); regresja pickera w wizardzie.
4. **Zapobieganie:** ALLOWED LIST; `custody_calendar_colors_test` + `booking_range_tap_test` zielone; goldeny stage_3.
5. **Pytania:** zamknięte GO — patrz decyzje powyżej.

### STOP — flow planu opieki (wymagane przez brief Stage 3)

Brief: *„`+ Zatwierdź` is the submit of the EXISTING flow (if the other parent approves today, keep that). If the existing flow differs from apply after confirm, STOP and describe.”*

**Dzisiejszy flow (z kodu LIVE):**

1. Rodzic otwiera **`CustodyScheduleWizard`** (`showCustodyScheduleWizard`) — osobna strona, nie formularz wklejony w ekran kalendarza.
2. Przycisk submit to **`Wyślij propozycję`** → `CalendarProvider.proposeSchedule` / `proposeScheduleDemo` → status **`pendingApproval`**.
3. Snackbar: *„Grafik wysłany do akceptacji…”*.
4. Drugi rodzic akceptuje w **`PendingScheduleBanner`** / czacie → `_respondToSchedule(approve: true)` → dopiero wtedy grafik **active** i kolory slotów.

**To nie jest** „jeden rodzic klika Zatwierdź i grafik od razu obowiązuje”.  
Guidelines §8.6 („Changes apply only after + Zatwierdź”) **rozjeżdżają się** z produkcyjnym dwustronnym approval — **zachowujemy istniejący propose→approve**, tylko restyl + ewentualna zmiana **etykiety** przycisku na `+ Zatwierdź` **po Twoim GO** (pyt. 1).

**Nie zmieniamy:** custody computation, swaps, exceptions, API, statusów schedule.

---

## 1) Git gate

- `git fetch`: OK  
- Working tree: **czyste** przed zapisem tego raportu  
- Bieżący HEAD workspace: `rebrand/stage-2` (`5858c9c…`) — Stage 2 już na `origin/rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `7702ea612863529fed196e2a96537af56ea61878` | 2026-11-29 18:59:22 +0100 | Merge pull request #15 …/rebrand/stage-2 |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:

- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

(`main` / `mobile/main` są ancestorami integration — integration **ahead**, nie behind.)

**SYNC nie wymagany.** Gate Turn A: **OK**.

Turn B utworzy **`rebrand/stage-3` from `origin/rebrand/integration`**.

Backend: Stage 3 **nie** rusza backendu. Railway auto-deploy: nie dotyczy.

---

## 2) ALLOWED LIST (Turn B)

Tylko te ścieżki wolno tworzyć/zmieniać (po `GO stage 3` + odpowiedziach):

| Path | Action / scope |
|---|---|
| `lib/features/calendar/calendar_screen.dart` | LIVE shell: header, legenda + day counts, toggle Miesiąc/Tydzień, month vs week body, day panel wiring; **bez** zmian API providerów |
| `lib/features/calendar/calendar_helpers.dart` | Pure helpers (np. day counts legend, week-row labels) + unit testy |
| `lib/features/calendar/widgets/legend_item.dart` | Restyle legendy (strong A/B, square, day counts) |
| `lib/features/calendar/widgets/selected_day_card.dart` | Restyle „Wybrany dzień”: chip opiekuna, events, add row (wywołanie istniejącego add) |
| `lib/features/calendar/widgets/day_action_buttons.dart` | Restyle „Zmiana opieki” → action (terracotta) |
| `lib/features/calendar/widgets/add_event_sheet.dart` | Restyle wizualny sheetu; submit / walidacja bez zmian logiki |
| `lib/features/calendar/widgets/schedule_setup_banner.dart` | Restyle; ten sam `onPressed` → wizard |
| `lib/features/calendar/widgets/pending_schedule_banner.dart` | Restyle; te same `onAccept` / `onReject` |
| `lib/features/calendar/widgets/schedule_request_card.dart` | Restyle karty propozycji (jeśli widoczna); callbacks bez zmian |
| `lib/features/calendar/widgets/swap_card.dart` | Restyle; logika accept/reject bez zmian |
| `lib/features/calendar/widgets/swap_request_sheet.dart` | Restyle; submit bez zmian |
| `lib/features/calendar/widgets/swap_reject_sheet.dart` | Restyle; submit bez zmian |
| `lib/features/calendar/widgets/swap_date_row.dart` | Restyle |
| `lib/features/calendar/widgets/exception_request_card.dart` | Restyle |
| `lib/features/calendar/widgets/exception_request_sheet.dart` | Restyle |
| `lib/features/calendar/widgets/*.dart` (nowe) | Np. week view rows, month/week toggle, day-count chip — **tylko** pod `lib/features/calendar/` |
| `lib/widgets/google_style_month_calendar.dart` | Month cells: soft fills `parentASoft`/`parentBSoft`, today olive square, outside muted, square event tags, radius 0; API widgetu bez łamania call sites |
| `lib/widgets/custody_schedule_wizard.dart` | Restyle planu opieki; submit nadal `proposeSchedule*`; etykieta wg pyt. 1 |
| `lib/widgets/booking_style_calendar_picker.dart` | Restyle tokenami / radius 0; **bez** zmiany `bookingApplyRangeTap` / trybów |
| `lib/widgets/mini_calendar_date_sheet.dart` | Restyle sheetu + `IosDateFieldRow`; **nie zmieniać** semantyki `bookingApplyRangeTap` |
| `test/goldens/**` | Goldeny Stage 3 (month / week / day panel) + manifest; widths 360/390/430; textScale 1.3/2.0 |
| `test/**` (nowe) | Unit: day-count helper; widget: toggle + week row opens day panel; **bez** edycji asercji logiki w `custody_calendar_colors_test` / `booking_range_tap_test` |
| `lib/l10n/en_overlay.dart` | **Tylko jeśli pyt. 5 = tak** — EN dla nowych stringów (`Miesiąc`, `Tydzień`, `+ Zatwierdź`, …) |
| `integration_test/screenshots_test.dart` | **Tylko jeśli potrzeba** — skrypt już szuka tekstu `Tydzień` / `Dzień`; dostosować selektory po dodaniu toggle |
| `docs/rebrand/impact-stage-3.md` | Ten raport + raw summaries po Turn B |

**Must stay green unchanged (logika):**

- `test/custody_calendar_colors_test.dart` — **zero** zmian asercji / setupu
- `test/booking_range_tap_test.dart` — **zero** zmian asercji logiki range-tap (wyjątek: wyłącznie listed visual assertions — tu ich nie ma)

**Read-only (używamy, nie edytujemy w 3):**

- `lib/providers/calendar_provider.dart`, `lib/data/repositories/calendar_repository.dart`, `lib/data/serializers/calendar_serializers.dart`
- `lib/utils/custody_schedule_utils.dart`, `lib/utils/custom_week_recurrence.dart`, `lib/models/calendar.dart` / enums
- `lib/theme/brand_tokens.dart`, `lib/theme/brand_text.dart` (używamy tokenów)
- `lib/widgets/parent_tab_scaffold.dart` — poza listą; używamy z `calendar_screen` bez edycji pliku (pyt. 8)
- Backend — poza Stage 3

**Poza listą = violation**, w szczególności: Start/finance/messaging screens, `CalendarProvider`, custody utils, Netlify/`web/**`/`main`.

---

## 3) Symbol / usage map (LIVE only)

### 3.1 Shell & month

| Symbol | Defined | Usages (LIVE) | Stage 3 intent |
|---|---|---|---|
| `CalendarScreen` | `calendar_screen.dart` | `parent_dashboard.dart`, `child_dashboard.dart` | Restyle + week toggle; te same focusDay / schedule callbacks |
| `_CalendarScreenState` / `_selectedDay` / `_focusedDay` | `calendar_screen.dart` | lokalne | Zachować; week row ustawia ten sam selected day |
| `_buildMonthCalendar` | `calendar_screen.dart` | body month | Zostaje; obok nowy week builder |
| `_buildDaySidePanel` / `_buildDayDetailBody` / `_showDayDetailSheet` | `calendar_screen.dart` | two-pane + mobile sheet | Wspólny panel dla month **i** week |
| `_openScheduleWizard` / `_respondToSchedule` / `_addEvent` / `_requestSwapForDay` | `calendar_screen.dart` | header / banners / day actions | **Bez** zmiany zachowania |
| `GoogleStyleMonthCalendar` | `google_style_month_calendar.dart` | tylko `CalendarScreen` | Visual cells/tags/today |
| `_DayCell` / `_DayNumber` / `_EventChip` | `google_style_month_calendar.dart` | wewnętrzne | Soft fill, olive today frame, square tags, radius 0 |
| `_custodyColor` / `_cellBackground` | `google_style_month_calendar.dart` | `_DayCell` | Soft tokens zamiast alpha(0.28) strong |

### 3.2 Day panel / legend / actions

| Symbol | Defined | Usages | Stage 3 intent |
|---|---|---|---|
| `SelectedDayCard` | `selected_day_card.dart` | `calendar_screen` day body | Chip opiekuna, events, add row UI |
| `LegendItem` | `legend_item.dart` | `calendar_screen` header | Strong A/B + opcjonalnie count w label |
| `DayActionButtons` | `day_action_buttons.dart` | `calendar_screen` | „Zmiana opieki” = action fill |
| `AddEventSheet` | `add_event_sheet.dart` | `calendar_screen` | Restyle; `addEvent` / edit bez zmian |
| `ScheduleSetupBanner` | `schedule_setup_banner.dart` | `calendar_screen` | Restyle |
| `PendingScheduleBanner` | `pending_schedule_banner.dart` | `calendar_screen` | Restyle; accept/reject bez zmian |
| Swap / exception cards & sheets | `widgets/swap_*`, `exception_*`, `schedule_request_card` | calendar + (cards reused in messaging? — `schedule_request_card` primarily calendar; messaging ma własne respond) | Restyle only |

### 3.3 Care plan / pickers

| Symbol | Defined | Usages | Stage 3 intent |
|---|---|---|---|
| `CustodyScheduleWizard` / `showCustodyScheduleWizard` | `custody_schedule_wizard.dart` | `calendar_screen._openScheduleWizard` | Restyle; `_submitProposal` bez zmiany kontraktu |
| `_submitProposal` → `proposeSchedule` / `proposeScheduleDemo` | wizard → provider | wizard only | **KEEP** pendingApproval flow |
| `BookingStyleCalendarPicker` / `BookingCalendarMode` | `booking_style_calendar_picker.dart` | `mini_calendar_date_sheet` | Visual only |
| `showMiniCalendarSheet` / `IosDateFieldRow` / `bookingApplyRangeTap` | `mini_calendar_date_sheet.dart` | wizard + `booking_range_tap_test` | Visual only; **nie ruszać** `bookingApplyRangeTap` |

### 3.4 Week view — **dziś brak**

W LIVE **nie ma** `CalendarFormat` / toggle Miesiąc|Tydzień / week rows.  
`integration_test/screenshots_test.dart` już próbuje `_tapByTextIfPresent(..., 'Tydzień')` (no-op gdy brak).

**Plan Turn B:** dodać tryb UI (local state) w `CalendarScreen` (+ ewentualnie nowy widget w `lib/features/calendar/widgets/`): 7 wierszy (serif date + weekday | parent tag + events); **cały wiersz** → ten sam day panel co month; **bez** osobnego „+ Termin” w week list.

### 3.5 Strings (PL w `context.tr`, EN w overlay po GO)

Istniejące m.in.: `Kalendarz opieki`, `U Mamy`, `U Taty`, `Zmiana opieki`, `Wyślij propozycję`, `Grafik opieki`, `Nowe zdarzenie`, `Zatwierdź`.  
Nowe prawdopodobne: `Miesiąc`, `Tydzień`, `+ Zatwierdź`, etykiety legendy z „N dni”, tagi „N termin(ów)” — **pyt. 5**.

### 3.6 Patterns opieki (read-only)

Enum LIVE: `weekAlternating` | `everyOtherWeekend` | `customWeek` (`lib/models/enums.dart`).  
Guidelines §8.6 wymienia też 2-2-3 / 5/2 — **nie ma ich w kodzie/API**. Stage 3 **nie** dodaje rytmów (byłoby HIGH / backend). **Pyt. 3.**

---

## 4) Web impact

- Praca wyłącznie na `rebrand/stage-3` → PR do `rebrand/integration`.  
- **Nic nie trafia na `main` / Netlify** w tym etapie.  
- Shared Flutter: po przyszłym SYNC web odziedziczy wygląd kalendarza — **OK** (ten sam produkt).  
- Brak zmian backendu / kontraktu API.  
- Pytanie web-only: **brak** (nie wymagamy osobnej zmiany web poza tym samym kodem Flutter).

---

## 5) Dependent tabs / features

| Area | Impact |
|---|---|
| Start | Pośredni: nawigacja do dnia kalendarza; bez edycji Start |
| Czat | Accept schedule / swap w bubble **poza** Stage 3 listą — nie restylujemy messaging; flow API bez zmian |
| **Kalendarz** | **Główny zakres** |
| Finanse | Brak |
| Dokumenty/Eksport | Brak |
| Dziecko | `ChildDashboard` embeduje ten sam `CalendarScreen` (read-only) — zobaczy nowy UI |
| Ustawienia | Brak |
| Login / onboarding / recovery | Brak (baseline faily pre-existing, nie ruszamy) |
| Demo / seed | Bez zmian seedu; goldeny na demo |
| Offline sync | Brak |
| E2E encryption | Brak |
| Push | Brak |
| English overlay | Nowe stringi → pyt. 5 |
| Analytics | **Nie** dodajemy nowych event names na toggle / week row |

---

## 6) Risk level

**MEDIUM** (plan Stage 3 = ⚠ MEDIUM).

Nie HIGH: bez models/serializers/API/DB/auth/encryption/payments/custody computation.  
Podbicie ryzyka względem Stage 2: **nowy week UI** + szeroki restyl shared pickers używanych w wizardzie.

---

## 7) Tests — coverage & gaps

### Baseline (Turn A) — raw summaries

```
flutter analyze:
412 issues found. (ran in 3.4s)
error • count: 0
(warning/info mixed; no analyzer errors)
```

```
flutter test:
00:11 +278 -2: Some tests failed.

Failing tests (PRE-EXISTING — do not fix in Stage 3):
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
    Expected: <2>  Actual: <null>
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
    Expected: true  Actual: <false>
```

`test/custody_calendar_colors_test.dart` — **PASS** (w suite).  
`test/booking_range_tap_test.dart` — **PASS** (w suite).

Backend `npm test`: **NOT RUN** (backend nietknięty).

### Turn B — raw summaries

```
flutter analyze:
372 issues found. (ran in 3.9s)
error • count: 0
(0 new analyzer errors vs Turn A)
```

```
flutter test:
00:12 +288 -2: Some tests failed.

Failing tests (PRE-EXISTING — unchanged):
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```

Must-stay-green:
- `test/custody_calendar_colors_test.dart` — **PASS**
- `test/booking_range_tap_test.dart` — **PASS**

New:
- `test/calendar_legend_counts_test.dart` — **PASS**
- `test/features/calendar/calendar_week_toggle_test.dart` — **PASS**
- `test/goldens/stage_3_calendar_test.dart` — **PASS** (6 goldens)

Backend `npm test`: **NOT RUN** (backend nietknięty).

Screenshots `integration_test/screenshots_test.dart` BEFORE/AFTER: **NOT RUN** (brak sesji simulatorskiej w tym Turn B; goldeny stage_3 pokrywają month/week).

### Gaps filled in Turn B

1. Unit day-count + weekDaysContaining — done.  
2. Month/Week toggle widget test — done.  
3. Goldeny month/week 360/390/430 + ts 1.3/2.0 — done.  
4. Semantics on day cells / week rows — done.  
5. Screenshots iOS BEFORE/AFTER — **NOT RUN** (patrz wyżej).  
6. Pre-existing recovery/cookie fails — not touched.

---

## 8) Questions for Kinga (numbered)

1. **Plan opieki / `+ Zatwierdź`:** potwierdzasz **zachowanie** propose → drugi rodzic akceptuje, a przycisk w wizardzie tylko **zmienia etykietę** z `Wyślij propozycję` na `+ Zatwierdź` (action)? (Zgodnie z STOP powyżej — **nie** „apply immediately”.)
2. **Form lokalizacji planu:** mock pokazuje plan **inline** na kalendarzu; LIVE = **osobna strona wizard**. Zostawiamy **wizard** (restyl), bez wklejania formularza w `CalendarScreen`?
3. **Rytmy 2-2-3 / 5/2** z guidelines — **nie ma** w enum/API. Zostawiamy tylko `weekAlternating` / `everyOtherWeekend` / `customWeek`?
4. **Widok tygodnia:** dodajemy nowy UI (7 wierszy) na danych z `getSlotsForDay` / `getEventsForDay` — OK? Domyślny start = **Miesiąc**?
5. **`lib/l10n/en_overlay.dart`:** dodać do ALLOWED LIST na nowe stringi?
6. **Tagi eventów w komórce:** mock „1 termin” vs dziś tytuł+czas w chipie. Wariant: **kwadratowy tag z tytułem** (zachować info) czy agregat „N termin(ów)”?
7. **Today vs selected:** guidelines = oliwkowa ramka **wokół numeru** dnia (today). Selected: dziś biała komórka + niebieska ramka. Propozycja: today = olive square na numerze; selected = olive/hair frame na komórce **bez** wymazywania soft fill — OK?
8. **`ParentTabScaffold`:** poza listą — używamy bez edycji pliku (jak Stage 2). OK?
9. **Wiersz „dodaj” w day panel:** mock ma input + `+`; dziś add z ikony w headerze. Dodać wiersz w panelu wywołujący istniejące `_addEvent` / `AddEventSheet`, **i zostawić** header add (reachable)?
10. **Child calendar:** ten sam restyl (read-only, bez „Zmiana opieki” / wizard) — OK?
11. **Goldeny Stage 3** w `test/goldens/stage_3/**` — month A/B, week, day panel; 360/390/430; ts 1.3/2.0 — OK?
12. **ALLOWED LIST:** potwierdź `en_overlay` (5) + ewentualnie `integration_test/screenshots_test.dart` + ten plik impact.

---

## 9) Open questions / keep reachable

- Swap / exception / pending banners — **zostają** (restyl), nawet jeśli mock ich nie pokazuje.  
- Header icons (grafik + add) — zostają jeśli day-panel add nie zastąpi w pełni (pyt. 9).  
- Messaging schedule accept — poza Stage 3 (bez restylu czatu).  
- Pattern list vs guidelines 2-2-3/5/2 — pyt. 3.

---

## 10) Visual target (checklist vs mock + guidelines §8.6)

- [ ] Month cells: fill `BrandTokens.parentASoft` / `parentBSoft` (nie alpha strong)
- [ ] Legend: strong `parentA` / `parentB` + day counts
- [ ] Today: olive square (numer / per guidelines)
- [ ] Outside-month muted
- [ ] Events: square tags (radius 0)
- [ ] Toggle Miesiąc/Tydzień: active = `action` + `creamLight`
- [ ] Week: 7 rows; whole row → day panel; no week-list „+ Termin”
- [ ] Day panel: custodian chip, „Zmiana opieki” action, events, add row
- [ ] Care plan submit: existing propose flow; label per pyt. 1
- [ ] Tokens only; radius 0 (except brand-allowed exceptions)
- [ ] No custody / swap / exception / API logic changes

---

*Turn A complete. No application code changed in this turn (only this impact report).*
