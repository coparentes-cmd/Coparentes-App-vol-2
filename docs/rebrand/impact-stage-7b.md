# Stage 7b — Impact report (Turn A)

**Turn:** A — ANALYSIS ONLY  
**Date:** 30 Nov 2026  
**Branch (po GO):** `rebrand/stage-7b` from `origin/rebrand/integration`  
**Backend:** **brak**  
**REVIEW GATE:** **NIE** (prezentacja ekranów za kamieniami + małe poprawki stringów; bez API/DB/auth contract)

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** za kamieniami pojawiają się 4 ekrany w stylu mock-upu (Plan / Kalendarz podgląd / Czat / Lista) z kolorowymi nagłówkami i „← Start”; bez emoji, Lottie i starego chrome; kalendarz nadal ten sam co u rodziców, tylko read-only.
2. **Ryzyko:** **ŚREDNIE** (duży restyle child UI + 1 opcjonalny parametr w `CalendarScreen` + etykieta czatu; bez API/DB; hub kamieni Stage 7 zostaje).
3. **Co mogłoby się zepsuć:** test `child_dashboard_profiles_test` (asercje Plan/mood/tytuł kalendarza/listy); przypadkowa zmiana wyglądu kalendarza rodziców; dziecko nadal widzi „Z dziećmi” jeśli nie poprawimy tytułu w `MessagingScreen`.
4. **Zapobieganie:** tylko ALLOWED LIST; kalendarz rodziców = param `null` + widget test „bez zmian”; kanał czatu `Rodzina` bez zmian; klucze list `child_lists_*` / `child_list_*` bez zmian; Lottie usuwamy z pubspec tylko jeśli zero innych użyć (dziś: zero w `.dart`).
5. **Pytania do Kingi (numerowane):**
   1. **Mood („Jak się dzisiaj czujesz?”):** YES = **usuń** sekcję / NO = zostaw pod planem jako 5 przycisków tekstowych „Źle…Super” (bez emoji). Dziś: tylko stan lokalny `_mood`, nie zapisuje się, nie wysyła, reset przy restarcie; nie ma na Twojej liście (kalendarz/czat/lista). **Propozycja: YES — usuń.**
   2. **Placeholder czatu „Napisz do rodziców”:** dziś compose hint to `'Wiadomość'` w `lib/widgets/message_compose_bar.dart` (poza ALLOWED LIST). Czy **rozszerzyć ALLOWED LIST** o ten plik (tylko hint gdy viewer = child), czy **odłożyć** do Stage 10?
   3. **Imiona rodziców w week view / day sheet:** helper z imionami wejdzie do Plan + header dziecka; `week_view.dart` i `selected_day_card.dart` nadal hard-codują „Mama”/„Tata” i **nie są** na ALLOWED LIST. OK zostawić Mama/Tata w siatce tygodnia i karcie dnia u dziecka w 7b, czy rozszerzyć listę?
   4. **Eyebrow czatu:** „MAMA I TATA” na sztywno, czy dynamicznie pierwsze imiona rodziców z workspace (demo: Anna / Marek)?
   5. **`test/child_dashboard_profiles_test.dart` + nowe testy/goldeny:** potwierdzasz na ALLOWED LIST (stage wymaga keep-green + goldeny czterech ekranów)?
   6. **Screenshots:** `integration_test/screenshots_test.dart` dziś łapie tylko hub (`child_dashboard_today`). Protokół pozwala rozszerzyć skrypt — OK dodać nawigację kamieniami do Plan/Kalendarz/Czat/Lista?

---

## 1) Git gate

- `git fetch`: OK
- Working tree: **czyste**
- Current branch: `rebrand/integration` (= `origin/rebrand/integration`)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `a820981ec34a3a7cd2d903b7f46dbfe8bae6611b` | 2026-11-30 20:36:13 +0100 | Merge pull request #24 …/rebrand/stage-7 |
| `origin/mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:
- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Backend: Stage 7b **nie** rusza backendu. Railway auto-deploy przy merge backend `main`: **nie dotyczy**.

Turn B utworzy **`rebrand/stage-7b`** from `origin/rebrand/integration` (po `GO stage 7b`).

---

## 2) LIVE confirmation (inventory)

| Path | Status |
|---|---|
| `lib/features/child/child_dashboard.dart` | **LIVE** (Stage 7: hub kamieni + IndexedStack Plan/Kalendarz/Czat/Lista) |
| `lib/screens/child/child_dashboard.dart` | **DEAD WRAPPER** — **nie edytować** |
| `lib/features/calendar/calendar_screen.dart` | **LIVE** |
| `lib/screens/calendar/calendar_screen.dart` | DEAD WRAPPER export |
| `lib/features/messaging/messaging_screen.dart` | **LIVE** |
| `lib/screens/messaging/messaging_screen.dart` | DEAD WRAPPER export |

Hub Stage 7 (trawa + 4 kamienie + settings) **zostaje**; 7b restyluje **treść za kamieniami** + bugfixy greeting/imion/emoji.

Stan po Stage 7 (odczyt LIVE):
- `_AnimatedGradientHeader` / Lottie avocado: **już usunięte** z `.dart` (zostały `pubspec` + `assets/lottie/avocado_workout.lottie`).
- Greeting hub: `Cześć, $firstName!` **bez** 👋; fallback imienia nadal **`Zosiu`** (bug 5a).
- Mood: nadal w Plan z emoji `MoodButton`.
- Kalendarz/Czat: owinięte `_wrapStoneDestination` (olive bar + „Wróć”) + własny AppBar/header ekranu.
- Czat child: `MessagingScreen(familyOnly: true)` → AppBar title = `familyCategoryDisplayLabel` (**„Z dziećmi”**) — bug do naprawy.
- Listy: klucze `child_lists_$userId` / legacy `child_list_$userId` — bez zmian kontraktu.

---

## 3) ALLOWED LIST (Turn B)

### 3a) Core

| Path | Scope |
|---|---|
| `lib/features/child/child_dashboard.dart` | Nawigacja IndexedStack / „← Start”; greeting bez „Zosiu”; usunięcie `_wrapStoneDestination` olive chrome na rzecz headerów ekranów; Plan/Lista restyle albo delegacja do `screens/**`; wire `CalendarScreen(childHeaderBuilder: …)`; mood wg pyt. 1. **Bez** zmiany logiki SP list / providerów. |
| `lib/features/child/widgets/**` | Wspólny child header; helper imion rodziców (pure); ewentualny restyle/usunięcie `mood_button.dart`; aktualizacja `ChildStoneHints.sleepAtParent` o imiona (fallback Mama/Tata). Modele `child_todo_models.dart` — **bez** zmiany kluczy/JSON. |
| `lib/features/child/screens/**` (nowe) | Ekrany Plan / Lista / (opcjonalnie wrapper Czat header) — prezentacja only. |
| `lib/features/calendar/calendar_screen.dart` | **TYLKO** jeden opcjonalny parametr konstruktora (builder embedded child header: viewMode + onChanged + dane legendy). Gdy `null` → **identyczne** drzewo co dziś dla rodziców. Zero zmian logiki add/swap/edit/`isReadOnly`. |
| `lib/features/messaging/messaging_screen.dart` | **TYLKO** title/label gdy viewer = child → „Czat”; rodzice nadal „Z dziećmi”. **Bez** zmiany `familyCategoryChannel` / `messaging_categories.dart`. |
| `lib/l10n/en_overlay.dart` | Nowe stringi PL→EN; usunięcie/aktualizacja wpisów z emoji mood jeśli mood znika. |
| `pubspec.yaml` | Usunąć `lottie` + `assets/lottie/` **tylko** jeśli nadal zero użyć w `.dart` (Turn A: zero). Plik assetu może zostać na dysku lub usunięty wraz z wpisem — w ramach tego samego pliku pubspec + ewentualnie nie-trackować assetu jeśli stage pozwala; **nie** ruszać innych zależności. |
| `docs/rebrand/impact-stage-7b.md` | Ten raport + raw summaries po Turn B. |
| `docs/rebrand/screens/stage-7b/**` | BEFORE/AFTER screenshots. |

### 3b) Tests / goldens (wymagane stage)

| Path | Scope |
|---|---|
| `test/child_dashboard_profiles_test.dart` | Keep green; asercje visual/string pod nowy chrome (lista zmienionych asercji w PR). |
| `test/child_stone_hints_test.dart` | Jeśli `sleepAtParent` przyjmie imiona. |
| `test/**` unit helper imion rodziców | Nowy plik pure helper. |
| `test/**` calendar parent-unchanged + child read-only | Widget test: parent `CalendarScreen()` bez param → brak regresji; child: brak add/swap/edit w month/week/day sheet. |
| `test/**` messaging child title „Czat” vs parent „Z dziećmi” | |
| `test/goldens/stage_7b/**` + test driver | Plan, Kalendarz month, Kalendarz week, Czat, Lista @ 360/390/430 + textScale 1.3/2.0; demo/test family only. |
| `integration_test/screenshots_test.dart` | Tylko jeśli pyt. 6 = TAK (protokół: extend allowed). |

### 3c) Wykluczone

| Path | Powód |
|---|---|
| `lib/config/messaging_categories.dart` | Channel id `Rodzina` / `familyCategoryDisplayLabel` dla rodziców — bez zmian |
| `lib/features/calendar/widgets/week_view.dart`, `selected_day_card.dart` | Poza listą (pyt. 3) |
| `lib/widgets/message_compose_bar.dart`, `inline_chat_panel.dart`, `message_bubble.dart` | Bubbles = Stage 10; placeholder = pyt. 2 |
| Hub Stage 7 widgets (`child_stone*.dart` layout) | Bez redesignu kamieni |
| `web/**`, `netlify.toml`, `main`, backend | Zakaz |
| DEAD wrappers `lib/screens/child|calendar|messaging/**` | Nie edytować |

**Poza listą = violation.**

---

## 4) Symbole / usages (LIVE)

### 4a) Child dashboard — zmiana prezentacji

| Symbol | Usages |
|---|---|
| `ChildDashboard` | `auth_home_resolver.dart`; DEAD export `screens/child/…`; `test/child_dashboard_profiles_test.dart`; `test/goldens/stage_7_child_hub_test.dart`; `test/must_change_password_gate_test.dart` (`isA<>` only) |
| `_wrapStoneDestination` | tylko `child_dashboard.dart` — zastąpić headerami ekranów + „← Start” |
| `_buildPlanScreen` / `_buildTodayPlanSection` | restyle Plan (terracotta header, rows 1 px, bez ikon) |
| `_buildListTab` + CRUD/persist | restyle Lista; **klucze SP bez zmian** |
| `_mood` + `MoodButton` | tylko Plan — decyzja pyt. 1 |
| `_custodianLabel` / `_handoverHint` | Plan; imiona przez pure helper |
| Greeting `user?.name.split(' ').first ?? 'Zosiu'` | hub — fallback → brak imienia → `Cześć!` |
| `ChildStoneHints.sleepAtParent` | hub sub-line; usages: `child_dashboard.dart`, `test/child_stone_hints_test.dart` |

### 4b) CalendarScreen — jeden opcjonalny parametr

| Symbol | Usages |
|---|---|
| `CalendarScreen` | Parent dashboard; child IndexedStack; `test/goldens/stage_3_calendar_test.dart`; `test/features/calendar/calendar_week_toggle_test.dart` |
| `isChild` / `isReadOnly` | już: child/observer → brak actions +, brak schedule banners, brak DayActionButtons, `onEventDoubleTap` null |
| `MonthWeekToggle` | w headerze rodziców; w child headerze (builder) |
| Legend Mama/Tata | dziś hard-code w `calendar_screen.dart` header — **zostaje dla rodziców**; child legend w builderze z helperem imion |

**Propozycja API (Turn B):** jeden parametr typu builder, np. `childHeaderBuilder`, który dostaje `viewMode`, `onViewModeChanged`, ewentualnie day-counts — żeby `MonthWeekToggle` żył w child headerze, a stan `_viewMode` został w `CalendarScreen`. Gdy `null` → istniejąca gałąź `ParentTabScaffold` bez zmian.

### 4c) MessagingScreen — tylko label

| Symbol | Usages |
|---|---|
| `familyCategoryDisplayLabel` (`'Z dziećmi'`) | `messaging_categories.dart`; AppBar title w `familyOnly` path (~L329); tab/parent paths ~L571, ~L671 — **rodzice bez zmian** |
| Child path `familyOnly \|\| role==child` | Scaffold + `InlineCategoryChatPanel(category: familyCategoryChannel)` — dane/E2E/send **bez zmian** |
| Compose hint `'Wiadomość'` | `message_compose_bar.dart` — poza listą (pyt. 2) |
| `showSenderName` / `senderNameColor` | już w `message_bubble.dart` + `messageBubbleStyleForRole` — Stage 10; **7b nie rusza** jeśli Stage 10 nie zmergowany (brak brancha `stage-10`) |

### 4d) Pure helper (nowy)

Propozycja: np. `parentFirstName(Workspace? ws, UserRole role, {String fallbackMama, String fallbackTata})` + ewentualnie `custodianSleepLine` / `legendLabel`.
Źródło imion: `workspace.members` z `role == parentA|parentB`, `name.split(' ').first` (demo: Anna / Marek). Fallback: dzisiejsze „Mama”/„Tata” / „mamy”/„taty”.
Usages po Turn B: Plan, child calendar header, `ChildStoneHints` — **nie** zmienia ról ani danych.

### 4e) Lottie

| Item | Stan Turn A |
|---|---|
| `import` / `Lottie.` w `*.dart` | **0** |
| `pubspec.yaml` `lottie:` + `assets/lottie/` | obecne — **do usunięcia** w 7b |
| `assets/lottie/avocado_workout.lottie` | plik na dysku; po usunięciu z pubspec nieużywany |

---

## 5) Plan mapowania (dziś → po 7b)

| Ekran | Dziś | Po 7b |
|---|---|---|
| **Plan** | AppBar olive + karty + ikony + mood emoji | Header terracotta + „← Start” + eyebrow (dzień) + „Plan na dziś” + „Dziś śpisz u \<imię\>.”; wiersze time/title/muted; 1 px olive; handover 2 px terracotta; empty state istniejący tekst; mood = pyt. 1 |
| **Kalendarz** | `_wrapStoneDestination` + `CalendarScreen` parent header „Kalendarz opieki” | Ten sam `CalendarScreen`; embedded child header cream: eyebrow „TYLKO PODGLĄD”, title „Kalendarz”, legend u \<A\>/\<B\>, `MonthWeekToggle`; month/week jak rodzice; read-only już w kodzie |
| **Czat** | Olive wrap + AppBar „Z dziećmi” | Header solace + „← Start”; eyebrow MAMA I TATA (pyt. 4); title „Czat”; sub „Piszesz do obojga…”; title fix w `MessagingScreen`; bubbles bez zmian (Stage 10) |
| **Lista** | AppBar acqua + ChoiceChip + Card/CheckboxListTile | Header acqua; tabs tekstowe list + „+ Nowa”; underline field „Dodaj coś do listy” + „Dodaj”; checkbox 22 px olive; Semantics „zrobione”; footer „Lista jest tylko Twoja.”; SP keys bez zmian |

Wspólne: tło `BrandTokens.bg` (Muślin); radius 0; linie 1 px zamiast kart; tap ≥ 44; system/swipe back działa (`PopScope` / `TabHistoryStack` jak dziś).

---

## 6) Web impact

- Praca tylko na `rebrand/stage-7b` → PR do `rebrand/integration`. **Nic nie idzie na `main` / Netlify.**
- LIVE pliki współdzielone: child (i lekko calendar/messaging) na branchu rebrand zobaczą zmiany; produkcja `main` — bez zmian.
- Kalendarz rodziców na rebrand: param `null` → drzewo jak dziś (udowodnione testem).

---

## 7) Dependent tabs / features

| Obszar | Impact |
|---|---|
| Start (parent) | Brak |
| Czat (parent) | Brak (label „Z dziećmi” zostaje) |
| Kalendarz (parent) | Tylko opcjonalny param default null — **musi** zostać byte-for-byte |
| Finanse / Dokumenty / Eksport | Brak |
| Dziecko | **Tak** — 4 ekrany za kamieniami |
| Ustawienia / appearance | Brak |
| Login / onboarding / recovery | Brak (gate test typowy) |
| Demo / seed | Demo parents Anna/Marek → imiona w Plan/legend |
| Offline sync | Listy lokalne — bez zmian kluczy; sync między urządzeniami = poza scope (patrz §11) |
| E2E encryption | Brak |
| Push | Brak |
| English overlay | Nowe stringi |
| Analytics | Brak nowych event names |

---

## 8) Risk

**MEDIUM (ŚREDNIE)** — duży restyle child screens + dotknięcie współdzielonego `CalendarScreen`/`MessagingScreen` (wąski zakres).  
Nie HIGH: brak models/API/DB/auth/payments/E2E contract; persystencja list bez zmian.

---

## 9) Tests

### Pokrycie dziś

- `test/child_dashboard_profiles_test.dart` — **PASS**; asercje: greeting z imieniem, 4 kamienie, mood w Plan, tytuł „Kalendarz opieki”, brak „Prośby”, snip czatu, „Moja lista jest pusta” / „Nowa lista”.
- `test/child_stone_hints_test.dart` — **PASS**.
- `test/goldens/stage_7_child_hub_test.dart` — **PASS** (hub; 7b nie powinien psuć hub goldens bez potrzeby — hub poza restylem 7b poza greeting fallback).
- `test/goldens/stage_3_calendar_test.dart` — parent calendar goldens — **nie update-goldens** poza listą; widget test „parent unchanged”.
- Read-only child calendar: częściowo (`calendarHasSwapTab == false`); **luka:** brak jawnych asercji „brak + / Zmiana opieki” w month/week/day sheet.

### Luki do wypełnienia (Turn B)

- Goldeny 4 ekranów (+ month i week) @ 360/390/430 + ts 1.3/2.0.
- Unit: helper imion rodziców.
- Widget: parent calendar unchanged; child calendar read-only (month/week/day sheet); child „Czat” vs parent „Z dziećmi”; greeting bez imienia = „Cześć!” (bez Zosiu); listy ładują stare klucze.
- Update `child_dashboard_profiles_test` pod nowy chrome.
- Screenshots BEFORE (integration na integration) / AFTER (stage-7b) — zależnie od pyt. 6 i Desktop/iCloud.

### Baseline (Turn A) — raw summaries

**flutter analyze:**
```
247 issues found. (ran in 3.9s)
```
Breakdown (rg na logu): **0** `error •`, **149** `warning •`, **98** `info •` — pre-existing; nie naprawiamy w 7b.

**flutter test:**
```
00:17 +370 -2: Some tests failed.

Failing tests:
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```
- `child_dashboard_profiles_test`: **PASS**
- `child_stone_hints_test`: **PASS**
- `stage_7_child_hub_test`: **PASS**
- Pre-existing fails: **nie naprawiamy** w Stage 7b.

**backend npm test:** NOT RUN (backend nietknięty).

---

## 10) Open questions / keep reachable

- Mood — pyt. 1 (YES remove / NO text buttons).
- Compose placeholder / bubble parent colours — pyt. 2 + Stage 10.
- Week/day Mama|Tata — pyt. 3.
- Czat eyebrow — pyt. 4.
- Nie usuwać: lista CRUD, calendar read-only data, family messaging send/E2E, hub kamieni, settings/exit dialog, system back.

---

## 11) Do następnej fazy (REPORT ONLY — nie naprawiać w 7b)

1. **Listy dziecka tylko na jednym urządzeniu** (`SharedPreferences`). Dziecko u mamy i u taty na różnych telefonach widzi **różne** listy. Sync wymaga zmiany backendu.
2. **Plan bierze tylko `slots.first` dnia.** W dzień przekazania linia „Dziś śpisz u…” może wskazać rodzica z rana zamiast nocnego. Sprawdzić na prawdziwych danych custody.

---

## 12) Plan Turn B (po `GO stage 7b`)

1. Branch `rebrand/stage-7b` from `origin/rebrand/integration`.
2. Tag `pre-stage-7b` na head integration przed prośbą o merge.
3. Wspólny child header + 4 ekrany; CalendarScreen optional builder; MessagingScreen child title; helper imion; greeting fallback; Lottie z pubspec; mood wg odpowiedzi.
4. Testy + goldeny; analyze/test; screenshots; PR → `rebrand/integration` (TEMPLATE D).
5. Nie merge bez `MERGE OK`.

---

## 13) Turn B — wykonanie (30 Nov 2026)

**Decyzja Kingi:** mood **USUNIĘTY**; `GO stage 7b`.

**Branch:** `rebrand/stage-7b` from `a820981e…`

### Wdrożone
- Wspólny `ChildDestinationHeader` + Plan (terracotta) / Kalendarz (cream + builder) / Czat (solace) / Lista (acqua)
- Mood usunięty; `mood_button.dart` usunięty
- Greeting bez „Zosiu” → `Cześć!` gdy brak imienia
- `ChildParentNames` (pure) + sleep/legend/czat eyebrow z imionami workspace
- `CalendarScreen.childHeaderBuilder` — parent bez param bez zmian (test)
- Child messaging: brak AppBar „Z dziećmi”; chrome „Czat” w child header
- Lottie usunięte z `pubspec` (0 użyć w `.dart`)
- Kalendarz/czat montowane dopiero po pierwszym wejściu w kamień (IndexedStack)

### Raw summaries (po Turn B)
**flutter analyze:**
```
249 issues found. (ran in 4.1s)
```
(0 new errors; +2 vs Turn A baseline z nowych test/info — pre-existing warnings/infos)

**flutter test:**
```
00:19 +399 -2: Some tests failed.
Failing tests:
  test/recovery_code_onboarding_test.dart: …
  test/services/cookie_consent_controller_test.dart: …
```
- Pre-existing fails — nie naprawiane
- Nowe/zmienione stage 7b: PASS (profiles, parent names, calendar/messaging, lists legacy key, goldens)

**Screenshots integration_test BEFORE/AFTER:** **NOT RUN** — workspace na iCloud Desktop (codesign); goldeny stage_7b w PR.

**iOS performance profile:** **NOT RUN** (ten sam powód).

### Zmienione asercje (`child_dashboard_profiles_test`)
- Brak mood („Jak się dzisiaj czujesz?” → `findsNothing`)
- Back: `← Start` zamiast tooltip `Wróć`
- Kalendarz: tytuł `Kalendarz` + `TYLKO PODGLĄD`; brak `Kalendarz opieki` / `Zmiana opieki` / `+`
- Czat: brak `Z dziećmi`
- Lista: `Lista jest tylko Twoja.` + `+ Nowa` + `Dodaj coś do listy`

### Poza scope (jak w §11 + pytania)
- Compose placeholder „Napisz do rodziców” — `message_compose_bar` poza ALLOWED (Stage 10)
- Mama/Tata w `week_view` / `selected_day_card` — poza ALLOWED
- Sync list między urządzeniami — backend later
