# Stage 7 — Impact report (Turn A)

**Turn:** B coded on `rebrand/stage-7` (from `origin/rebrand/integration` @ `592c13b0…`)  
**Date:** 30 Nov 2026  
**Backend:** **brak** (tylko prezentacja panelu dziecka; C10 = istniejąca lista lokalna).  
**REVIEW GATE (C12):** **NIE** (layout/visual child hub; bez API/DB/auth contract).

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** panel dziecka dostaje trawę + 4 kamienie (Plan / Kalendarz / Czat / Lista) zamiast dzisiejszego „Dzisiaj + gradient + awokado Lottie + mood + bottom nav”; treść planów / kalendarza / czatu / list zostaje, tylko wejście wygląda jak mock-up v11.
2. **Ryzyko:** **ŚREDNIE** (duża przebudowa hubu + nawigacji dziecka; wspólny kod web/mobile na branchu rebrand; bez API/DB; emoji/mood i „Zmień profil” muszą zostać reachable).
3. **Co mogłoby się zepsuć:** test `child_dashboard_profiles_test` (asercje bottom nav / greeting z 👋 / mood); tap targets kamieni; wolna trawa (dziś ~2,7 MB); web child login na tym samym pliku LIVE na branchu rebrand (nie na `main`).
4. **Zapobieganie:** tylko ALLOWED LIST (+ prośba o 2–3 pliki test/l10n); kamienie = nawigacja do istniejących ekranów; mood + switch profilu nie usuwamy; `cacheWidth` + compress ≤ 400 KB; zero backendu.
5. **Pytania do Kingi — ODPOWIEDZI (30 Nov 2026 ~18:05):**
   1. **Bottom nav:** **TAK** — usuwamy; nawigacja tylko kamieniami (+ back do huba).
   2. **Mood:** **na kamieniu** = wewnątrz ekranu kamienia **Plan** (nie na hubie).
   3. **„Zmień profil” / wyjście:** **ikona koła zębatego** (`Icons.settings`) w **prawym górnym rogu huba** → ten sam dialog wyjścia z panelu (`_showExitDialog` / logout). Hub bez starej ikony `switch_account`.
   4. **Etykieta kamienia:** **„Czat”** (nie „Z dziećmi”).
   5. **Logo CO + data** na hubie: **TAK**.
   6. **ALLOWED LIST:** **zgodnie z instrukcją** → tak na to, czego protokół/stage wymaga: `test/child_dashboard_profiles_test.dart` (keep green), `lib/l10n/en_overlay.dart` (nowe stringi), `docs/rebrand/screens/stage-7/**` + impact; goldeny już na liście stage.
   7–10. **Jeszcze bez jawnej odpowiedzi** — domyślnie przyjmuję: C10 = istniejąca lista bez restylu; kolory §9 w `widgets/*`; profil FPS z `~/development`; baseline faili zostają. Potwierdź przy GO jeśli inaczej.

### 5b) Pyt. 3 — decyzja (Kinga, 30 Nov ~18:08)

Wyjście z panelu: **koło zębate** w prawym górnym rogu huba → istniejący dialog „Zmień profil” / logout. Funkcja reachable; wizualnie settings zamiast `switch_account`.

---

## 1) Git gate

- `git fetch`: OK
- Working tree: **czyste** (`git status --porcelain` puste)
- Current branch: `rebrand/integration` (= `origin/rebrand/integration`)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `592c13b0be09abf4ba14bbec9bf272138526bd0e` | 2026-11-30 17:57:56 +0100 | Merge pull request #23 from …/rebrand/stage-6 |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 from …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:
- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Backend: Stage 7 **nie** rusza backendu. Railway auto-deploy przy merge backend `main`: **nie dotyczy**.

Turn B utworzy **`rebrand/stage-7`** from `origin/rebrand/integration` (po `GO stage 7`).

---

## 2) ALLOWED LIST (Turn B) — propozycja

Źródło stage prompt + inventory (LIVE only).

### 2a) Core (ze stage)

| Path | Scope |
|---|---|
| `lib/features/child/child_dashboard.dart` | **LIVE** hub: trawa + overlay + greeting + 4 kamienie; IndexedStack / nawigacja do istniejących treści; usunięcie Lottie + `_AnimatedGradientHeader`; mood + switch profilu = reachable (lokalizacja = pyt. 2–3). **Bez** zmiany logiki list (`SharedPreferences`), calendar/messaging providers, auth. |
| `lib/features/child/widgets/*` | Nowe: `ChildStone` / painter / clip path, grass backdrop, hint helpers; ewentualny restyle `MoodButton` jeśli mood zostaje (bez emoji? — pyt. 2). `child_todo_models.dart` — tylko jeśli potrzeba (modele list **bez** zmiany persystencji). |
| `assets/branding/grass-olive.*` | Skopiować z `docs/rebrand/assets/grass-olive.png`, **skompresować ≤ 400 KB**; w UI `Image`/`DecorationImage` z `cacheWidth`. |
| `pubspec.yaml` | Tylko wpis assetu jeśli potrzeba (folder `assets/branding/` już jest w pubspec). |
| `test/goldens/**` (stage_7) | Goldeny huba kamieni: width 360/390/430 + textScale 1.3/2.0; manifest. |

### 2b) Prośba o rozszerzenie (pyt. 6)

| Path | Scope |
|---|---|
| `test/child_dashboard_profiles_test.dart` | Dostosować asercje visual/nav (greeting bez 👋; nawigacja kamieniami zamiast bottom nav). **Keep green.** Lista zmienionych asercji w PR. |
| `lib/l10n/en_overlay.dart` | Angielski dla nowych PL stringów (`Dziś śpisz u mamy.` / `…taty.`, hinty kamieni, Semantics). |
| `docs/rebrand/screens/stage-7/**` | BEFORE/AFTER ze screenshots script (po Turn B). |
| `docs/rebrand/impact-stage-7.md` | Ten raport + raw summaries po Turn B. |

### 2c) Wykluczone

| Path | Powód |
|---|---|
| `lib/screens/calendar/**`, `lib/features/calendar/**` | Kamień otwiera istniejący `CalendarScreen` — bez restylu w 7 |
| `lib/screens/messaging/**`, `lib/features/messaging/**` | Kamień → istniejący `MessagingScreen(familyOnly: true)` — bez restylu (C13) |
| `lib/widgets/floating_bottom_nav_shell.dart` | C9 parent; child hub i tak nie powinien go wymagać jeśli usuwamy bottom nav |
| `lib/theme/brand_tokens.dart` | Poza listą — chyba że Kinga rozszerzy (pyt. 8) |
| `web/**`, `netlify.toml`, `main`, backend | Zakaz |
| `lib/screens/child/child_dashboard.dart` | **DEAD WRAPPER** (export) — nie edytować |

**Poza listą = violation.**

---

## 3) Turn A — mapa sekcji/akcji DZISIAJ → gdzie po Stage 7

Źródło: LIVE `lib/features/child/child_dashboard.dart` + inventory §7.

| # | Dziś (sekcja / akcja) | Gdzie po Stage 7 |
|---|---|---|
| 1 | Tab **Dzisiaj** (index 0) — hub z greetingiem | **Hub kamieni** (trawa + greeting + 4 stones). Nie ma osobnego „tab Dzisiaj” na mock-up. |
| 2 | Greeting `Cześć, <imię>! 👋` + data dnia | Hub: `Cześć, <imię>!` (Hanken 700 40, cream + soft shadow); **bez emoji**. Sub: `Dziś śpisz u <mamy/taty>.` (15 px) z custody slot. Data top-right = pyt. 5. |
| 3 | Lottie `avocado_workout` | **Usuwamy z UI** (guidelines: no mascots). Asset może zostać w repo — nie kasujemy pliku poza ALLOWED LIST. |
| 4 | `_AnimatedGradientHeader` (teal/blue/green) | **Usuwamy**; zastępuje grass + overlay `rgba(24,26,12,.55)→0` 300 px. |
| 5 | Przycisk **Zmień profil** (`_showExitDialog` → logout) | **Zostaje reachable** — proponowane: hub top-right (pyt. 3). Też na ekranie Listy dziś. |
| 6 | Sekcja **Plan na dziś** (`_buildTodayPlanSection`: opiekun, handover, eventy dnia) | **Wewnątrz kamienia Plan** (tap → istniejący widok planu / „today”). Hint kamienia: np. `N spraw` z liczby eventów (+ ewentualnie slot). |
| 7 | Mood: „Jak się dzisiaj czujesz?” + 5× `MoodButton` emoji | **Nie na mock-up** — lokalizacja = pyt. 2. Funkcji nie usuwamy. |
| 8 | Tab **Kalendarz** → `CalendarScreen` | Kamień **Kalendarz** → ten sam screen. Hint: najbliższe wydarzenie z danych (jak „basen w środę”). |
| 9 | Tab **Z dziećmi** (`familyCategoryDisplayLabel`) → `MessagingScreen(familyOnly: true)` | Kamień **Czat** (lub „Z dziećmi” — pyt. 4) → ten sam screen. Hint: unread z `countUnreadThreadsForViewer` / analog. |
| 10 | Tab **Lista** → `_buildListTab` (listy lokalne SP) | Kamień **Lista** → C10 istniejąca checklista. Hint: np. liczba pozycji / puste. **Bez** zmiany modelu `ChildTodoList` / kluczy `child_lists_*`. |
| 11 | Akcje Listy: Nowa lista, dodaj/edytuj/usuń/toggle item, switch list | **Wewnątrz** ekranu kamienia Lista (jak dziś w tabie). |
| 12 | `BottomNavigationBar` 4 zakładki | Mock: **brak**. Propozycja: usunąć; back z głębokiego ekranu → hub (pyt. 1). `TabHistoryStack` / browser back dostosować w tym samym pliku LIVE. |
| 13 | `FloatingBottomNavShell` padding | Znika wraz z bottom nav (jeśli pyt. 1 = tak). |

**Poniżej kamieni na hubie:** domyślnie **nic** z mock-up (tylko greeting + stones). Mood tylko jeśli Kinga wybierze wariant B.

---

## 4) Symbole / usages (LIVE)

### 4a) Zmiana / usunięcie prezentacji w LIVE dashboard

| Symbol | Plik | Usages |
|---|---|---|
| `ChildDashboard` | `lib/features/child/child_dashboard.dart` | `auth_home_resolver.dart`; export `lib/screens/child/child_dashboard.dart`; `test/child_dashboard_profiles_test.dart`; `test/must_change_password_gate_test.dart` (tylko `isA<ChildDashboard>()` — bez UI) |
| `_ChildDashboardState` / `_navigateToTab` / `_handleDashboardBack` | ten sam | tylko ten plik |
| `_buildTodayTab` | ten sam | IndexedStack child 0 — przebudowa na hub kamieni |
| `_buildTodayPlanSection` | ten sam | dziś w Today; po 7 za kamieniem Plan |
| `_buildListTab` + lista helpers (`_loadLists`, `_persistLists`, …) | ten sam | za kamieniem Lista; **logika bez zmian** |
| `_showExitDialog` | ten sam | hub (+ Lista) — keep |
| `_custodianLabel` / `_handoverHint` | ten sam | sub-line „Dziś śpisz…” + plan detail |
| `_AnimatedGradientHeader` | ten sam | **usunąć klasę** |
| `MoodButton` | `lib/features/child/widgets/mood_button.dart` | tylko `child_dashboard.dart` (5×) |
| `ChildTodoList` / `ChildListItem` | `widgets/child_todo_models.dart` | tylko child dashboard — **bez zmiany kontraktu** |
| Lottie `assets/lottie/avocado_workout.lottie` | call site w child_dashboard | usunąć z UI |

### 4b) Nowe symbole (propozycja Turn B, w `widgets/`)

| Symbol | Rola |
|---|---|
| `ChildStone` (lub `_StoneButton`) | CustomPainter/ClipPath, 5 warstw §9, Semantics, onTap |
| Grass / overlay backdrop | `DecorationImage` + `cacheWidth`, gradient 300 px |
| Hint formatters | czyste funkcje (event count, next event, unread, list count) — unit-test jeśli non-trivial |

### 4c) Odczyt bez edycji (poza listą)

- `CalendarScreen`, `MessagingScreen`, `CalendarProvider.getSlotsForDay` / `getEventsForDay`, `countUnreadThreadsForViewer` (`lib/utils/messaging_helpers.dart`), `BrandTokens` / `BrandText` (Hanken), `logo_znak` asset.
- Backend: **brak**.

### 4d) Stringi (touch)

| PL (dziś / nowy) | Uwagi |
|---|---|
| `Cześć` + imię | Dziś + `! 👋` → bez emoji, `!` zostaje (guidelines: wyjątek marketing; tu greeting mock ma `!`) |
| `Dziś śpisz u mamy.` / `…taty.` / brak slotu | **Nowe** — `context.tr` + en_overlay |
| `Plan na dziś`, `Kalendarz`, `Lista` | Istnieją |
| `Czat` vs `Z dziećmi` | pyt. 4 |
| Hinty: `N spraw`, `N nowe`, tytuł eventów | z danych; plural PL |
| Semantics: `Plan na dziś, 3 sprawy, przycisk` | wymagane stage |
| Mood copy | zostaje jeśli mood visible |

---

## 5) Web impact

- Praca tylko na `rebrand/stage-7` → PR do `rebrand/integration`. **Nic nie idzie na `main` / Netlify.**
- LIVE plik jest współdzielony: child web na branchu rebrand **zobaczy** nowy hub (C18: web rebrand later). Na produkcji `main` — bez zmian.
- Pytanie (już w §5): czy to OK (jak Stage 6 auth)? **Tak na rebrand branch.**

---

## 6) Dependent tabs / features

| Obszar | Impact |
|---|---|
| Start (parent) | Brak |
| Czat (parent) | Brak |
| Kalendarz | Child otwiera ten sam `CalendarScreen` — bez edycji pliku |
| Finanse / Dokumenty / Eksport | Brak |
| Dziecko (login → dashboard) | **Tak** — hub + nawigacja |
| Ustawienia | Brak |
| Login/registration/onboarding/recovery | Brak (gate test tylko `isA<ChildDashboard>`) |
| Demo / seed | Child demo nadal `configureChildTestSession` — OK |
| Offline sync | Listy lokalne SP — bez zmian kluczy |
| E2E encryption | Brak |
| Push | Brak |
| English overlay | Nowe stringi (pyt. 6) |
| Analytics | Brak nowych eventów |

---

## 7) Risk

**MEDIUM (ŚREDNIE)** — duży UI child hub + zmiana chrome nawigacji; nie HIGH (brak models/API/auth/DB/payments).  
HIGH unikać: nie ruszać persystencji list, providerów, endpointów.

---

## 8) Tests

### Pokrycie dziś

- `test/child_dashboard_profiles_test.dart` — **zielony** na baseline; asercje: greeting z 👋, bottom nav `Dzisiaj/Kalendarz/Z dziećmi/Lista`, mood, plan, kalendarz, czat, lista.
- `test/must_change_password_gate_test.dart` — typ widgetu.
- Goldeny: **brak** stage_7; screenshots `integration_test` → `child_dashboard_today`.

### Luki do wypełnienia (Turn B)

- Goldeny hub kamieni (360/390/430 × 1.0 + 390×1.3/2.0).
- Update `child_dashboard_profiles_test` (jeśli ALLOWED).
- Unit: hint formatters jeśli non-trivial.
- Performance: DevTools frame times na iOS sim + starszy profile — raport w impact po Turn B; **prawdziwy check = Kinga TestFlight Stage 9**.
- Screenshots BEFORE (integration) / AFTER (stage-7).

### Baseline (Turn A) — raw summaries

**flutter analyze:**
```
258 issues found. (ran in 3.7s)
```
(Breakdown: **0** `error`, **162** `warning`, **96** `info` — pre-existing; nie naprawiamy w 7.)

**flutter test:**
```
00:18 +362 -2: Some tests failed.

Failing tests:
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```
- `child_dashboard_profiles_test`: **PASS** (+362 includes it).
- Pre-existing fails: **nie naprawiamy** w Stage 7 (pyt. 10).

**backend npm test:** NOT RUN (backend nietknięty).

**iOS performance profile:** NOT RUN (Turn A — dopiero Turn B na `~/development/...`).

**Asset grass dziś:** `docs/rebrand/assets/grass-olive.png` = **2 693 826 B**, 780×1688 PNG — wymaga compress ≤ 400 KB przed `assets/branding/`.

---

## 9) Open questions / keep reachable

1. Mood (emoji) vs guidelines — decyzja Kingi.
2. Inner screens (kalendarz/czat/lista chrome) = guidelines §12.6 `TODO` — **poza** Stage 7.
3. C9 dotyczy parent tabs; child bottom nav = decyzja Stage 7 (pyt. 1).
4. Nie usuwać: switch profilu, lista CRUD, plan/custody, calendar, messaging.

---

## 10) Plan Turn B (po GO)

1. Branch `rebrand/stage-7` from `origin/rebrand/integration`.
2. Tag `pre-stage-7` na head integration przed merge-prośbą.
3. Compress + copy grass; hub + 4 stones; wire taps.
4. Update profiles test + en_overlay (jeśli TAK).
5. Goldeny + analyze/test; profile FPS; screenshots; PR → `rebrand/integration`.
6. Nie merge bez `MERGE OK`.

---

## 11) Turn B — wykonanie (30 Nov 2026)

**Branch:** `rebrand/stage-7` from `592c13b0…`

### Decyzje wdrożone
- Bottom nav usunięty; IndexedStack hub + Plan / Kalendarz / Czat / Lista
- Mood wewnątrz Plan
- Koło zębate (settings) → dialog wyjścia
- Kamień „Czat”; logo + data na hubie
- Grass JPEG ≤ 400 KB (`assets/branding/grass-olive.jpg`, 336 KB) + `cacheWidth`
- C10: istniejąca lista bez głębokiego restylu

### Raw summaries (po Turn B)
**flutter analyze** `lib/features/child`:
```
1 issue found. (ran in 2.4s)
```
(pre-existing `use_key_in_widget_constructors` na MoodButton — 0 new errors)

**flutter test:**
```
00:17 +370 -2: Some tests failed.
Failing tests:
  test/recovery_code_onboarding_test.dart: …
  test/services/cookie_consent_controller_test.dart: …
```
- `child_dashboard_profiles_test`: **PASS**
- `child_stone_hints_test`: **PASS**
- `stage_7_child_hub_test` goldens: **PASS** (5)

**iOS performance profile:** **NOT RUN** — workspace na iCloud Desktop (ryzyko codesign); prawdziwy check = Kinga TestFlight Stage 9. Symulator widoczny (`Coparentes F1 iPhone`), ale profilowanie zostawione na `~/development` / SIMULATOR CHECK Kingi.

**Screenshots integration_test BEFORE/AFTER:** **NOT RUN** (ten sam powód Desktop/iCloud; goldeny stage_7 są w PR).

### Zmienione asercje (lista do PR)
- `test/child_dashboard_profiles_test.dart`: greeting bez 👋; brak `BottomNavigationBar`; 4× `ChildStone`; nawigacja tapami kamieni + `Wróć`; mood na ekranie Plan; etykieta Czat
- Nowe: `test/child_stone_hints_test.dart`, `test/goldens/stage_7_*`
