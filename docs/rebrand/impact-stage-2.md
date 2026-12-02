# Stage 2 — Impact report

**Turn:** B complete (awaiting PR / MERGE OK)  
**Date:** 29 Nov 2026  
**Branch:** `rebrand/stage-2` from `origin/rebrand/integration` (`88c29de…`)  
**Mock-up:** `docs/rebrand/mockups/dashboard-start-F-v3.png`  
**LIVE Start:** `lib/features/parent/widgets/dashboard_home.dart`

### GO decisions (Kinga + defaults)

1. Child switcher — **brak** na LIVE Start → nie dodano.
2. Multi-dziecko w nagłówku — **`dzieci`** (Kinga).
3. U Ciebie → „są/jest z Tobą”; u drugiego → „u mamy/taty”.
4. Puste 01/03 → `onOpenMessagingTab` / `onOpenFinanceTab` (tab-only).
5. `en_overlay.dart` — dodane do zakresu Stage 2.
6. `TrialEndingBanner` — bez restylu.
7. Settings + HC — zostają w headerze.
8. Feed taby usunięte z UI Start → wiersze 01–04 + NAJBLIŻSZE.
9. Kwota UI — `zł`.
10. Bez edycji `ParentTabScaffold` — Start używa `Scaffold` + `AppContentShell`.
11. Goldeny stage_2 — wygenerowane.
12. Ten raport zaktualizowany po Turn B.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** ekran Start rodzica wygląda jak mock-up F-v3 — tint nagłówka wg opiekuna dnia, zdanie „dziecko jest u…”, wiersze 01–04 i „NAJBLIŻSZE”; te same dane z providerów; nawigacja jak dziś.
2. **Ryzyko:** **NISKIE** (tylko prezentacja Start; bez API/DB/auth/providerów; plan §Stage 2 = low). Residual: regresja tapów / banerów / touru.
3. **Co mogłoby się zepsuć:** złe mapowanie 01–04 → Czat/Kalendarz/Finanse; zniknięcie ustawień / HC / tour / PartnerPending; multi-dziecko w nagłówku; web na `main` **bez** zmian (OK).
4. **Zapobieganie:** tylko ALLOWED LIST; te same callbacki nawigacji; goldeny + testy tapów; banery/tour zostają; brak nowych eventów analytics na tapach.
5. **Pytania do Kingi (numerowane):**
   1. **Child switcher** — w LIVE Start **nie ma** przełącznika dziecka (demo: Zosia + Tomek). Stage brief mówi „kept (restyled)”. Traktować jako **brak elementu do restylu** (nie dodajemy nowego), dopóki nie wskażesz istniejącego widgetu?
   2. **Nagłówek przy wielu dzieciach** — mock: jedno imię. Demo ma dwoje. Reguła: **pierwsze** `workspace.children`, „Zosia i Tomek”, czy „dzieci”?
   3. **Copy gdy dziecko u Ciebie** — mock STAN 2: „…jest z Tobą do…”. Brief: „…jest u mamy/taty…”. Potwierdzasz wariant **z Tobą** gdy `custodian == currentUser.role`, inaczej **u mamy/taty**?
   4. **Puste stany wierszy 01/03/04** — dziś: Czat/Finanse nawigują tylko gdy jest thread/expense; family empty → `onOpenChatCategory`. Czy puste 01/03 mogą dostać **nowe callbacki** `onOpenMessagingTab` / `onOpenFinanceTab` w `DashboardHome` + `parent_dashboard.dart` (tylko `_navigateToTab`, bez logiki biznesowej)?
   5. **`lib/l10n/en_overlay.dart`** — poza brief ALLOWED LIST, a Stage B wymaga EN dla nowych stringów. **Dodać do ALLOWED LIST?**
   6. **`TrialEndingBanner`** (`lib/widgets/trial_ending_banner.dart`) — poza listą. Zostawić **bez** restylu w 2, czy dodać do ALLOWED LIST?
   7. **Ustawienia + badge HC** — dziś w headerze Start. Mock ich nie pokazuje. **Zostawić w restylowanym headerze** (reachable), OK?
   8. **Feed taby** (Wiadomości / Finanse / Kalendarz / Rodzina) — znikają na rzecz 01–04 + NAJBLIŻSZE. Potwierdzasz usunięcie z UI Start (nawigacja zachowana wierszami; listy threadów zostają na tabie Czat)?
   9. **Kwota Finanse** — baseline `pendingCount=2`, `totalPending=173.75`. Format meta: `2 · 173,75 zł` (PL) vs `PLN` z baseline — OK **zł** w UI?
   10. **`ParentTabScaffold`** — poza listą; użyjemy go z `headerColor: BrandTokens.headerParentA/B` i wyższym headerem, **bez** edycji pliku. Jeśli layout mocka wymaga zmiany scaffoldu — STOP i pytamy. OK?
   11. **Goldeny** — `test/goldens/stage_2/**`: Start (custodian A + B), widths 360/390/430, textScale 1.3/2.0 — OK?
   12. **ALLOWED LIST Turn B** — dodać `docs/rebrand/impact-stage-2.md` (aktualizacja po Turn B)?

---

## 1) Git gate

- `git fetch`: OK
- Working tree: **czyste** (`git status` → nothing to commit) przed zapisem tego raportu
- Stage 1c: **domknięte** na `origin/rebrand/integration` (#14)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `88c29de14f699f29d0a99068bc0de2de9eb262d1` | 2026-11-29 18:27:38 +0100 | Merge pull request #14 from …/rebrand/stage-1c |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 from …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:

- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

(`git rev-list --left-right --count` vs `main` / `mobile/main`: `18	0` — integration **ahead**, nie behind.)

**SYNC nie wymagany.** Gate Turn A: **OK**.

Uwaga: workspace HEAD = `rebrand/stage-1c` (już zmergowany). Turn B utworzy **`rebrand/stage-2` from `origin/rebrand/integration`**.

Backend: Stage 2 **nie** rusza backendu. Railway auto-deploy: nie dotyczy.

---

## 2) ALLOWED LIST (Turn B)

Tylko te ścieżki wolno tworzyć/zmieniać (po GO + odpowiedziach):

| Path | Action / scope |
|---|---|
| `lib/features/parent/widgets/dashboard_home.dart` | **LIVE Start** — nowy layout F-v3; dane z istniejących providerów; te same (lub uzgodnione) callbacki nawigacji |
| `lib/features/parent/widgets/today_card.dart` | Restyle / wchłonąć w header band albo uprościć jeśli treść przeniesiona do `dashboard_home` — **bez** zmiany kontraktu jeśli nadal używane |
| `lib/features/parent/widgets/next_handover_bar.dart` | Restyle linii „następne przekazanie” (mock: pod nagłówkiem) |
| `lib/features/parent/widgets/day_agenda_list.dart` | Restyle pod „NAJBLIŻSZE” **albo** zastąpić nowym widgetem w tym folderze; zachować nawigację `onOpenCalendarDay` |
| `lib/features/parent/widgets/onboarding_tour_card.dart` | Kept + restyle wizualny (logika touru bez zmian) |
| `lib/features/parent/widgets/partner_pending_banner.dart` | Kept + restyle wizualny |
| `lib/features/parent/widgets/message_thread_preview.dart` | Restyle jeśli nadal używane na Start; nie usuwać pliku |
| `lib/features/parent/widgets/child_chip.dart` | Restyle tokenami jeśli użyte; nie usuwać |
| `lib/features/parent/widgets/stat_card.dart` | **DEAD na Start** (brak call sites poza definicją) — restyle opcjonalnie; **nie usuwać** |
| `lib/features/parent/widgets/finance_snapshot_card.dart` | **DEAD na Start** — j.w.; nie usuwać |
| `lib/features/parent/widgets/*.dart` (nowe) | Np. numbered row, NAJBLIŻSZE row, pure label helpers w tym folderze |
| `lib/features/parent/parent_dashboard.dart` | **Tylko** jeśli pyt. 4 = tak (nowe callbacki tab-only). Bez zmiany tabów / C9 |
| `test/goldens/**` | Goldeny Stage 2 + manifest |
| `test/**` (nowe widget / unit testy Start) | Tapy 01–04, label/baseline display, goldeny variants |
| `docs/rebrand/impact-stage-2.md` | Ten raport + raw summaries po Turn B (pyt. 12) |

**Read-only (używamy, nie edytujemy w 2):**

- `lib/theme/brand_tokens.dart` (`headerParentA` `#BDD2CD`, `headerParentB` `#E6C3B2`, `solace`, …)
- `lib/theme/brand_text.dart` (`display`, `eyebrow`, `navItem`, …)
- `lib/widgets/parent_tab_scaffold.dart`
- `lib/widgets/trial_ending_banner.dart` (chyba że pyt. 6)
- `assets/branding/logo_znak.png` (+ @2x/@3x jeśli są)
- providers / models / API / `web/**` / `netlify.toml` / `main`

**Poza listą = violation**, w szczególności: bottom nav restyle (osobny / C9), child dashboard, calendar/finance screens, backend.

---

## 3) Symbol impact — LIVE usages

### `DashboardHome` (główna zmiana prezentacji)

| Call site | Path | Notes |
|---|---|---|
| Definition | `lib/features/parent/widgets/dashboard_home.dart` | StatefulWidget; callbacki: `onOpenCalendarDay`, `onOpenChatThread`, `onOpenFinanceExpense`, `onOpenChatCategory` |
| Parent shell | `lib/features/parent/parent_dashboard.dart:175` | Jedyny LIVE call site |
| DEAD wrapper | `lib/screens/dashboard/parent_dashboard.dart` | export only — **nie ruszać** |

**API widgetu:** zachować 4 callbacki; ewentualnie **dodać** tab-only callbacki tylko po „tak” na pyt. 4. Bez zmian kluczy / routes / analytics names.

### Widgets w `lib/features/parent/widgets/` — LIVE vs DEAD na Start

| Symbol | LIVE Start? | Usages (lib/) |
|---|---|---|
| `TodayCard` | TAK (`dashboard_home`) | tylko `dashboard_home.dart` |
| `NextHandoverBar` | TAK | tylko `dashboard_home.dart` |
| `DayAgendaList` | TAK | tylko `dashboard_home.dart` |
| `OnboardingTourCard` | TAK | tylko `dashboard_home.dart` (+ logika `presentParentInviteFromTour` w tym pliku; test stringowy `test/onboarding_tour_parent_invite_test.dart`) |
| `PartnerPendingBanner` | TAK | tylko `dashboard_home.dart` |
| `MessageThreadPreview` | TAK (feed) | `dashboard_home.dart` |
| `ChildChip` | pośrednio | `message_thread_preview.dart`, `finance_snapshot_card.dart`, `stat_card.dart` |
| `FinanceSnapshotCard` | NIE (DEAD) | brak call sites |
| `StatCard` | NIE (DEAD) | brak call sites |

### Private / feed symbols w `dashboard_home.dart` (do wymiany UI)

- `_DashboardFeedTab`, `_FeedTabBar`, `_FeedEmpty`, `_FinanceFeedTile`, `_CalendarFeed`, `_SimpleFeedTile` — dziś lokalne; po redesignie mogą zniknąć z UI Start **jeśli** nawigacja 01–04 + NAJBLIŻSZE pokrywa te same cele (pyt. 8).
- `_openSettings` → `SettingsScreen` — **zostawić reachable** (pyt. 7).

### Dane / providers (read-only)

| Dane UI | Źródło (bez zmian) |
|---|---|
| Opiekun dnia / tint | `CalendarProvider.getSlotsForDay(today)` → `custodian` → `BrandTokens.headerParentA/B` |
| „do &lt;dzień&gt; &lt;hh:mm&gt;” | `CalendarProvider.getNextHandover()` + `formatNextHandoverLabel` / slot `handoverTime` (istniejące utils) |
| Unread Czat rodzic | `countUnreadMessagesForViewer(parentThreads, viewerId)` |
| Next event (wiersz 02) | `upcomingEvents` / `todayEvents` z `CalendarProvider` |
| Finanse pending · amount | `FinanceProvider.pendingCount` / `totalPending` (baseline 2 / 173.75) |
| Czat dziecko | family threads / `onOpenChatCategory(familyCategoryChannel)` |
| Imię rodzica (eyebrow) | `AppProvider.currentUser.name` (first token) |
| Dziecko (nagłówek) | `AppProvider.currentWorkspace.children` — **reguła multi TBD pyt. 2** |
| Drugi rodzic (wiersz 01) | drugi adult z `workspace.members` (parentA/parentB) |

### Baseline.md vs Start

| Pole | baseline.md | Użycie w Stage 2 |
|---|---|---|
| `pendingCount` = 2 | TAK (finance demo) | meta wiersza 03 |
| `totalPending` = 173.75 PLN | TAK | meta wiersza 03 |
| Next handover | **NOT RUN** | UI z runtime `getNextHandover()`; nie da się „równać” baseline bez dopisania wartości |
| Unread counts | **NOT RUN** | j.w. z `MessagingProvider` |

Acceptance „values equal baseline.md” → **egzekwować dla finansów** (pending count + suma); handover/unread = z providerów, baseline nie ma liczb.

### Analytics events on Start taps — **lista (z kodu)**

W `lib/features/parent/**` **brak** wywołań `AnalyticsService.logEvent` / `logScreen` na tapach kart / feed / settings.

Globalnie `logEvent` występuje tylko: `sign_up`, `login`, `demo_enter` (`app_provider.dart`) — **nie** z Start taps.

Przy wejściu do home: `AnalyticsService.instance.logScreen('home_parent')` w `lib/main.dart` (`_AppGate`) — **nie** na tap Start.

`AnalyticsNavigatorObserver` loguje tylko named `Route.settings.name`; `SettingsScreen` push z Start = **unnamed** → brak logScreen.

**Wniosek acceptance:** na tapach Start dziś **nie pali się żaden** event analytics. Stage 2 musi to zachować (nie dodawać nowych `logEvent` na 01–04 / NAJBLIŻSZE / ustawienia). Lista eventów tap = **(pusta)**.

---

## 4) Web impact

- Zmiany tylko na branchach `rebrand/*` → PR do `rebrand/integration`.
- **Nic nie trafia na `main`** / Netlify.
- Kod Start jest shared Flutter: web na produkcji (`main`) **bez** tej UI; mobile fork wizualnie inny do czasu osobnego planu web (C18).
- Pytanie web: **brak** — nie robimy zmian web-only w Stage 2.

---

## 5) Dependent tabs / features

| Area | Impact |
|---|---|
| Start | **TAK** — pełny restyle LIVE `dashboard_home` |
| Czat | Pośredni: tap 01/04 → istniejące `_openChatThread` / `_openChatCategory` |
| Kalendarz | Pośredni: tap 02 / NAJBLIŻSZE / Wszystkie → `_openCalendarOnDay` |
| Finanse | Pośredni: tap 03 → `_openFinanceExpense` (lub tab-only po pyt. 4) |
| Dokumenty / Eksport | Brak (C9 tabs bez zmian w 2) |
| Dziecko (child login / child dashboard) | Brak w Stage 2 |
| Ustawienia | Gear z Start musi zostać (pyt. 7); ekran Settings poza listą |
| Login / registration / recovery | Brak (poza OnboardingTourCard restyle) |
| Demo mode & seed | Read-only; wartości finance = baseline |
| Offline sync | Brak zmian; istniejące poll przy otwarciu Czat/Finanse w shellu |
| E2E encryption | Brak |
| Push | Brak |
| English overlay | Nowe stringi → pyt. 5 `en_overlay.dart` |
| Analytics | Zachować **brak** tap events (sekcja 3) |
| Bottom nav | **Nie** w Stage 2 (C9; mock „Dziecko” ≠ dzisiejsze Dokumenty) |

---

## 6) Risk level

**LOW** (plan Stage 2; presentation only; no models / API / DB / auth / encryption / payments / onboarding state machine).

Residual **MEDIUM-feeling** edges (mitigated, not elevating formal level): navigation mapping, multi-child copy, tour/banner chrome.

---

## 7) Tests — coverage & gaps

### Existing (relevant)

- `test/rebrand_baseline/finance_baseline_test.dart` — pending 2 / 173.75 — **musi zostać zielony** (nie zmieniamy providera).
- `test/onboarding_tour_parent_invite_test.dart` — string/source checks tour — nie psuć API touru.
- `test/recovery_code_onboarding_test.dart` — **pre-existing FAIL** (nie naprawiamy).
- `test/services/cookie_consent_controller_test.dart` — **pre-existing FAIL**.
- Brak goldenów / widget testów parent Start dziś.

### Gaps do wypełnienia w Turn B

1. Widget testy: tap 01→`onOpenChatThread` / category; 02→`onOpenCalendarDay`; 03→finance callback; 04→family; „Wszystkie”→calendar.
2. Assercje wyświetlanej meta Finanse vs `pendingCount`/`totalPending` na demo seed.
3. Goldeny Stage 2: header tint A vs B; variants 360/390/430 × textScale 1.3/2.0.
4. (Opcjonalnie) pure unit test helperów etykiet custody / daty eyebrow, jeśli wyciągnięte do osobnego pliku w `widgets/`.

---

## 8) Baseline raw summaries (Turn A)

`flutter analyze`

```
502 issues found. (ran in 3.7s)
```

`flutter test`

```
00:15 +264 -2: Some tests failed.
```

Failing (pre-existing; **nie naprawiane** w Stage 2):

- `test/recovery_code_onboarding_test.dart` — `registerWorkspace: no client E2E setup, tour starts at step 2`
- `test/services/cookie_consent_controller_test.dart` — `first visit shows collapsed banner`

Backend `npm test`: **NOT RUN** (Stage 2 nie dotyka backendu).

---

## 9) Planned layout mapping (for GO)

| Mock / brief | Implementation plan (presentation) |
|---|---|
| Eyebrow `DZIŚ · <dzień> <dd.mm>` + parent name | `BrandText.eyebrow` + `DemoTime`/`DateFormat` + first name |
| Header band custodian tint | `BrandTokens.headerParentA` / `headerParentB` from **today’s slot custodian** (nie roleColor zalogowanego) |
| Serif heading | `BrandText.display` + copy z pyt. 3 |
| Next handover line | restyle `NextHandoverBar` / inline under heading; tap → `onOpenCalendarDay(handover.date)` |
| Logo znak on 1 px solace line | `Image.asset('assets/branding/logo_znak.png')` + `Border`/`Divider` `BrandTokens.solace` |
| Rows 01–04 | new widgets; taps = today’s destinations |
| NAJBLIŻSZE (3) + Wszystkie | top 3 `upcomingEvents`; date chip colour by custodian that day; Wszystkie → calendar |
| Tour + banners | keep widgets; restyle colours/radius→tokens (`BrandTokens.radius = 0`) |
| Child switcher | pyt. 1 |

---

## 10) Open questions (summary)

Rozstrzygnięte przy GO (sekcja top). Brak otwartych blokerów.

---

## 11) Turn B — raw summaries

`flutter analyze`

```
412 issues found. (ran in 3.4s)
```

(Baseline Turn A: `502`. Spadek przez oczyszczenie martwych importów w `widgets/*` — **0 new issues**.)

`lib/features/parent` analyze: **No issues found.**

`flutter test`

```
00:12 +278 -2: Some tests failed.
```

Failing (pre-existing; nie naprawiane):

- `test/recovery_code_onboarding_test.dart` — `registerWorkspace: no client E2E setup, tour starts at step 2`
- `test/services/cookie_consent_controller_test.dart` — `first visit shows collapsed banner`

Nowe zielone: labels unit + Start nav widget + 6 goldenów Stage 2 + finance baseline.

### Screenshots iOS BEFORE/AFTER

**NOT RUN** — brak uruchomienia `integration_test/screenshots_test.dart` na symulatorze w tej sesji (do Kingi / CI). Goldeny Stage 2 w `test/goldens/stage_2/` pokrywają Start.

### Analytics on Start taps

Lista bez zmian: **(pusta)** — żadnych nowych `logEvent` na 01–04 / NAJBLIŻSZE / ustawienia.

### Changed / added assertions (for PR)

- `test/features/parent/dashboard_start_labels_test.dart` — nowe
- `test/features/parent/dashboard_home_nav_test.dart` — nowe (nawigacja + baseline finance meta)
- `test/goldens/stage_2_dashboard_home_test.dart` — nowe goldeny

### Tag `pre-stage-2`

Do utworzenia na `origin/rebrand/integration` **przed** prośbą o merge (Turn B protocol).
