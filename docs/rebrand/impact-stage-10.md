# Stage 10 — Impact report (Turn A + Turn B)

**Turn:** B — po GO z poprawkami (2 Dec 2026)  
**Branch:** `rebrand/stage-10` from `origin/rebrand/integration` @ `18131d05`  
**Tag rollback:** `pre-stage-10` → `18131d05`  
**Backend w tym PR:** **brak** (Czat UI + lokalny fix `findPending*` w froncie)  
**REVIEW GATE:** nie (C13 kontynuacja po Stage 9)

### DECISIONS FROM KINGA (2 Dec 2026 — locked)

1. **GO stage 10 z poprawkami** — 2a (system card) + 2b (exact-date match) + 2c (status na starych kartach).
2. Nagłówki: **BrandText.h1** (nie Newsreader) — zgodne z księgą.
3. Przycisk „+ Nowy wątek” bez czekania na Dokumenty — OK.
4. Wyjście / chrome Czat: jak inne zakładki (`ParentTabScaffold`), bez osobnego scaffoldu.
5. Martwe `CategoryChip` / `GeneralInboxTile`: **nie pokazywać**; pliki zostają.
6. Separatory dnia (DZIŚ / WCZORAJ / data): TAK, styl Teal.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** Czat dostaje look Teal (lista → rozmowa jak WhatsApp, bez kart/cieni/fioletowego „+”), czytelne zakładki, bąbelki radius 0, compose „Wyślij” + spinacz. Przy `GO stage 10` wchodzi też **obowiązkowy fix 2b**: stare wnioski o zamianę nie pokażą już Akceptuj/Odrzuć na niewłaściwy, nowszy wniosek.
2. **Ryzyko:** **ŚREDNIE** — wizualnie niskie, ale 2b zmienia logikę dopasowania przycisków do wniosku (bez API/modeli). Źle zrobione = znikną przyciski na poprawnej wiadomości albo (bez fixu) dalej akceptuje się zły wniosek.
3. **Co mogłoby się zepsuć:** wejście z Kalendarza/Startu do „Zmiana grafiku”; unread na zakładce; Akceptuj/Odrzuć na właściwym wniosku; compose/załączniki/emoji/countdown; wygląd shared `MessageComposeBar` jeśli użyty poza Czat (dziś tylko Czat).
4. **Zapobieganie:** FROZEN poza ALLOWED LIST; 2b tylko trzy `findPending*` + unit testy; kontrakt widget testami; goldeny demo; PR → `rebrand/integration` (nie `main`); backend nietknięty.
5. **Pytania (ponumerowane):**
   1. **`GO stage 10`** (Part 1 + **2b**) czy **`GO stage 10 z poprawkami`** (+ **2a** system card + **2c** status na starych kartach)?
   2. Live `BrandText.h1` = Hanken 22 (nie Newsreader). Brief mówi „Czat w Newsreader (BrandText.h1)”. **A)** tytuł = `BrandText.h1`/`ink` (token truth) / **B)** wyjątek Newsreader dla tytułu Czat (jak hero, poza pięcioma rozmiarami)?
   3. Nazwy wątków „~20 px Newsreader” — skala ma 17/22. **A)** `BrandText.h1` (22) / **B)** `BrandText.m` (17) / **C)** osobny Newsreader ~20 (wyjątek)?
   4. Dokumenty **nie mają** jeszcze FAB „+ Nowy …” (Stage 11). CTA Czat budujemy wg briefu (`action`/`actionFg`, ≥52, radius 0, nad tab barem) — **OK**?
   5. `ParentTabScaffold` **poza** ALLOWED LIST (header card / `headerParentB`). W Czat **wyjdziemy** z tego scaffoldu i zbudujemy header w `messaging_screen` (tint + 2 px acqua), żeby nie ruszać Finanse/Dokumenty — **OK**?
   6. `CategoryChip` / `GeneralInboxTile` — **0 call sites** w LIVE (martwe). Restyle „na zapas” na ALLOWED LIST / **B)** zostaw, opisz w final-review?
   7. Separatory dnia (DZIŚ / WCZORAJ / 20 LIS) **dziś nie istnieją** w `thread_messages_list` — dodajemy w stylingu listy (ALLOWED). Etykiety PL + `en_overlay` — **OK**?

---

## 1) Git gate

- `git fetch`: OK  
- Working tree: **czyste**  
- Current branch: `rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `18131d05bcd10b484d988f996617cb0e7113da10` | 2026-12-02 11:23:13 +0100 | Merge pull request #37 …/rebrand/stage-9 |
| `origin/mobile/main` | `452a329fbff234dfd5944d08a2e9ce1e277efaa5` | 2026-12-02 11:46:00 +0100 | Merge pull request #38 from …/rebrand/integration |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |

Divergence:
- `origin/rebrand/integration..origin/main` → **0**
- `origin/rebrand/integration..origin/mobile/main` → **1** (tylko merge commit PR #38: parents = `main` tip + integration tip)
- `git diff origin/rebrand/integration origin/mobile/main` → **pusty** (brak różnicy treści)
- `merge-base --is-ancestor integration mobile/main` → **YES**

**SYNC nie wymagany** — jedyny „extra” commit na `mobile/main` to merge **integration → mobile** (release), bez unikalnej treści do wciągnięcia w integration. Gate Turn A: **OK**.

Po GO: branch `rebrand/stage-10` z `origin/rebrand/integration`.

---

## 2) ALLOWED LIST (Turn B — tylko to)

| Path | Zakres |
|---|---|
| `lib/features/messaging/messaging_screen.dart` | build / styling only; **nie** constructor, **nie** `open*` / `handleBack` logika |
| `lib/features/messaging/thread_screen.dart` | styling only |
| `lib/features/messaging/widgets/thread_tile.dart` | styling only |
| `lib/features/messaging/widgets/general_inbox_tile.dart` | styling only |
| `lib/features/messaging/widgets/category_chip.dart` | styling only |
| `lib/features/messaging/widgets/thread_messages_list.dart` | styling only (+ day separators presentation) |
| `lib/features/messaging/widgets/message_bubble.dart` | styling + **Part 2a tylko przy „z poprawkami”** |
| `lib/features/messaging/widgets/swap_message_actions.dart` | styling (handlery bez zmian) |
| `lib/features/messaging/widgets/schedule_message_actions.dart` | styling (handlery bez zmian) |
| `lib/features/messaging/widgets/inline_chat_panel.dart` | styling only |
| `lib/features/messaging/widgets/new_thread_sheet.dart` | styling only |
| `lib/utils/messaging_helpers.dart` | **TYLKO** `MessageBubbleStyle`, `messageBubbleStyleForRole`, `imessageBubbleRadius`, `imessageChatBackground` |
| `lib/utils/swap_message_utils.dart` | **TYLKO** `findPendingSwapForMessage`, `findPendingExceptionForMessage`, `findPendingScheduleForMessage` (+ ich testy) — **Part 2b** |
| `lib/widgets/message_compose_bar.dart` | styling only (generic) |
| `lib/widgets/message_status_indicator.dart` | styling only |
| `lib/widgets/message_reaction_widgets.dart` | styling only |
| `lib/widgets/message_tag_widgets.dart` | styling only |
| `lib/widgets/message_send_countdown_bar.dart` | styling only |
| `lib/l10n/en_overlay.dart` | new strings only |
| `test/**` / goldens dla powyższych | nowe + ewentualne asercje wizualne |
| `docs/rebrand/impact-stage-10.md` | ten raport |
| `docs/rebrand/screens/stage-10/**` | screenshoty Turn B |

**LIVE path:** `lib/features/messaging/*` (`lib/screens/messaging/messaging_screen.dart` = re-export barrel — **nie edytować**).  
Inventory (`docs/rebrand/inventory.md` §9): LIVE = features + widgets jak wyżej.

---

## 3) FROZEN touch points — file:line (NIE na ALLOWED LIST poza 2b)

### 3a) Kategorie / kanały (kontrakt z backendem)

| Symbol | Plik:linie | Na ALLOWED? |
|---|---|---|
| `familyCategoryChannel`, `scheduleCategoryChannel`, `allTabLabel`, label helpers | `lib/config/messaging_categories.dart:2–27` | **NIE** |
| `messagingNavChips`, `isFamilyChannel`, `isScheduleChannel`, `isParentsInboxChannel`, `findCategoryChannel`, `categoryChannelSubtitle`, `threadListTitle` | `messaging_categories.dart:47–223` | **NIE** |
| Backend `SYSTEM_SCHEDULE_CATEGORY` / `SWAP_MESSAGING_CATEGORY = 'Zmiana grafiku'` | `coparentes-backend-main/src/services/threads.js`, `calendar.js:20` | **NIE** (backend) |

### 3b) Parsing / nagłówki systemowych wiadomości

| Symbol | Plik:linie | Na ALLOWED? |
|---|---|---|
| `swapRequestMessageHeader` / `scheduleProposalMessageHeader` / `exceptionRequestMessageHeader` | `lib/utils/swap_message_utils.dart:5–7` | **NIE** (frozen) |
| `isSwapRequestMessage` / `isScheduleProposalMessage` / `isExceptionRequestMessage` | `:11–21` | **NIE** |
| Prefiksy linii `Okres:` / `Oryginalny dzień:` / `Proponowany dzień:` | `:38–41`, `:61–65` | **NIE** |
| `parsePlDateFromText`, `_parseExceptionRangeStart` | `:23–46` | **NIE** |
| `canRespondTo*`, `messageHasActionableResponse`, `lastActionableMessageIndex` | `:143–244` | **NIE** |
| **`findPendingSwapForMessage`** (fallback L89–90 = BUG 2b) | `:48–91` | **TAK — tylko ciało matchingu (2b)** |
| **`findPendingScheduleForMessage`** | `:93–107` | **TAK — tylko 2b** |
| **`findPendingExceptionForMessage`** (fallback L139–140 = BUG 2b) | `:109–141` | **TAK — tylko 2b** |

### 3c) Dashboard → Czat deep-link

| Symbol | Plik:linie | Na ALLOWED? |
|---|---|---|
| `_openChatThread` | `lib/features/parent/parent_dashboard.dart:68–74` | **NIE** |
| `_openChatCategory` | `:76–82` | **NIE** |
| `MessagingScreen(...)` wiring `openThreadId` / `openCategory` / request ids / `onReturnTab` | `:197–205` | **NIE** |
| `onScheduleRejected` → `_openChatCategory(scheduleCategoryChannel)` | `:209–210` | **NIE** |
| `_returnFromChatThread` / `handleBack` via `_messagingKey` | `:110–117`, `:123–126` | **NIE** |
| Child dashboard `MessagingScreen` + `handleBack` | `lib/features/child/child_dashboard.dart` (~192, ~91) | **NIE** |

### 3d) MessagingScreen API / nawigacja (styling build OK)

| Symbol | Plik:linie | Na ALLOWED? |
|---|---|---|
| Constructor `openThreadId`, `openThreadRequestId`, `openCategory`, `openCategoryRequestId`, `onReturnTab`, `familyOnly`, `isTabActive` | `messaging_screen.dart:28–46` | **NIE zmieniać sygnatury** |
| `didUpdateWidget` open* scheduling | `:108–117` | **NIE** |
| `_scheduleOpenCategory` / `_scheduleOpenThread` / `_openCategoryConversation` / `_openThreadById` / `_closeConversation` | `:120–227` | **NIE** (logika) |
| `handleBack` | `:242–251` | **NIE** (logika; wizualny „←” woła to samo) |
| `_newThread` | `:850+` | **NIE zmieniać handler** (tylko UI przycisku) |
| Unread badge `countUnreadMessagesForViewer` w Tab „Nieprzeczytane” | `:521–576` | **zostaje zachowanie**; restyle TabBar OK |

### 3e) Provider / data / models / E2E / hash

| Obszar | Plik (przykład) | Na ALLOWED? |
|---|---|---|
| `MessagingProvider` (load, send, tags, reactions, `openCategoryChannel` L603) | `lib/providers/messaging_provider.dart` | **NIE** |
| `lib/data/**` (repo, serializers `messageType`) | `messaging_repository.dart`, `api_serializers.dart` | **NIE** |
| `lib/models/**` (`Message.messageType`, `hash`, `categoryIcon`/`categoryColor` na wątku) | `lib/models/messaging.dart:75–112` | **NIE** — tile **przestaje** używać ikony/koloru kategorii w UI |
| E2E widgets | `e2e_chat_gate.dart`, `e2e_message_text.dart`, `e2e_unlock_sheet.dart` | **NIE** |
| Message integrity / hash | model + provider send path | **NIE** |

### 3f) Backend (read-only potwierdzenie kontraktu)

| Funkcja | Plik:linie | Rola |
|---|---|---|
| `buildSwapRequestMessage` + nagłówki PL | `calendar.js:29–44` | treść rozpoznawana przez front |
| `notifySwapInMessagingThread` | `calendar.js:83–105` | system message → kanał |
| `formatPlDate` (**local** `getDate`/`getMonth`) | `calendar.js:22–27` | patrz „Do następnej fazy” |
| `formatPlDate` UTC w custody | `custody/dateUtils.js:1–6` | exceptions/schedule — inny helper |
| `notifyScheduleThread` | `custody/messaging.js` | propozycje / wyjątki |

**Backend nie jest w ALLOWED LIST. Merge backend `main` = auto-deploy Railway** (`docs/rebrand/release-backend.md`) — tu **nie** dotykamy.

### 3g) Call site 2b w UI (nie edytujemy logiki poza findPending*)

`message_bubble.dart:64–84` woła trzy `findPending*`; `thread_messages_list.dart:31–38` woła `lastActionableMessageIndex` → te same findery. Po 2b przyciski znikają na starych wiadomościach z datami bez exact match — zamierzone.

---

## 4) Symbole do zmiany (ALLOWED) + usages

### 4a) Bubble style (`messaging_helpers.dart` — tylko te symbole)

| Symbol | Definicja | Usages LIVE |
|---|---|---|
| `imessageBubbleRadius` | `:174–197` | `message_bubble.dart:174` |
| `imessageChatBackground` | `:200` (`#F6F7FA`) | `thread_screen.dart:273`, `inline_chat_panel.dart:494` |
| `MessageBubbleStyle` + `messageBubbleStyleForRole` | `:214–267` (coral/accent + hardcodes `0xFF3A2A28`…`0xFFE8ECF2`) | `message_bubble.dart:62` |

**Plan:** radius 0; mine = `parentASoft` bez border; theirs = `paper` + 1 px `hair`; sender name = `parentA` / `muted` (nie coral); usunąć wymienione `Color(0x…)`.

### 4b) Ekrany / kafle

| Symbol / UI | Plik | Usages |
|---|---|---|
| `_buildHeaderSearchField`, TabBar, `_buildNewThreadButton` (fioletowe koło 34) | `messaging_screen.dart:529–666` | tylko ten ekran |
| `_buildConversationBackHeader` | `:264–301` | family/schedule filter + rozmowy |
| `ThreadTile` (ikona kategorii, card-ish row) | `thread_tile.dart` | `messaging_screen.dart:839` |
| `GeneralInboxTile` / `CategoryChip` | własne pliki | **0 callers** obecnie |
| `SwapMessageActions` / `ScheduleMessageActions` | actions widgets | `message_bubble.dart` (~351–372) |
| `MessageComposeBar` greys | `message_compose_bar.dart:236+` | `thread_screen`, `inline_chat_panel`, test |
| Reactions sheet greys / shadows | `message_bubble.dart:518+`, `message_reaction_widgets.dart:157+` | Czat |
| `_readBlue` status | `message_status_indicator.dart:22` | status w bubble |

### 4c) Part 2b — zamierzona zmiana zachowania

**Dziś (BUG):** jeśli daty w treści nie matchują żadnego pending → `pending.sort` → `pending.first` (najnowszy tego nadawcy) — `swap_message_utils.dart:89–90` i `:139–140`.  
**Po 2b:** przy obecnych datach / `Okres:` bez exact match → `null` (bez przycisków). Fallback „najnowszy” **tylko** gdy wiadomość **nie ma** dat.  
**Schedule:** przyciski tylko na **najnowszej** wiadomości „Propozycja grafiku opieki” od tego proposera (dziś każdy proposal header + pending schedule pokazuje przyciski).

### 4d) Part 2a / 2c — OPEN (tylko przy „z poprawkami”)

- **2a:** `message.messageType == 'system'` → full-width system card (solace top, eyebrow warn, tytuł Newsreader) — presentation only w `message_bubble.dart`.  
- **2c:** status „Zaakceptowany”/`plus` / „Odrzucony”/`muted` gdy exact date match do non-pending; inaczej nic.

### 4e) Nowe stringi (kandydaci → `context.tr` + `en_overlay`)

Już w overlay m.in.: `Wyślij`, `Dodaj załącznik`, `drugi rodzic`, `Zaakceptowany`, `Odrzucony`, `Nowy wątek`, `Nieprzeczytane`.  
Do dodania / dopięcia: `Z kalendarza:`, `Z KALENDARZA`, ewentualnie `DZIŚ`/`WCZORAJ` (Start ma eyebrow `DZIŚ` w `dashboard_start_labels.dart` — Czat może współdzielić lub dodać własne klucze tr).

---

## 5) Web impact

- Praca wyłącznie na `rebrand/stage-10` → PR do `rebrand/integration`.  
- **`main` / Netlify nietknięte** (C1).  
- Shared Flutter: Czat jest też w web buildzie z tego codebase — ale **nie** wchodzi na produkcyjny web, dopóki ktoś nie zrobi SYNC `main`←rebrand (poza tym stage).  
- Pytanie web: **nie** robimy osobnych zmian web-only. Compose bar jest generic — zmiana stylu będzie widoczna wszędzie, gdzie jest użyty (dziś tylko messaging).

---

## 6) Dependent tabs / features

| Obszar | Ryzyko Stage 10 |
|---|---|
| Start | deep-link `_openChatThread` / category — frozen; regresja tylko jeśli popsujemy open* |
| Czat | **w zakresie** |
| Kalendarz | system messages + Akceptuj/Odrzuć w wątku — **2b krytyczne**; `onScheduleRejected` opens category |
| Finanse | brak bezpośredni; shared compose **nie** używany |
| Dokumenty/Eksport | brak (FAB wzorzec dopiero Stage 11) |
| Dziecko | `MessagingScreen(familyOnly)` — restyle header/bubbles/compose dotyczy też child chat |
| Ustawienia | brak |
| Login / onboarding / recovery | brak (pre-existing fail testów zostaje) |
| Demo / seed | goldeny + widget testy na demo |
| Offline sync | nie ruszamy provider/poll |
| E2E encryption | e2e_* frozen; gate/unlock bez zmian |
| Push | nie |
| English overlay | tylko nowe klucze |
| Analytics | nie zmieniamy event names |

---

## 7) Risk level

**MEDIUM (ŚREDNIE)**

- Nie HIGH: brak zmian models / API contract / DB / auth / E2E keys / payments.  
- MEDIUM przez **2b** (logika przycisków swap/exception/schedule) + szeroki restyle shared compose/tags/reactions.

---

## 8) Tests — istniejące / luki / plan

### Istniejące (wybrane)

- `test/messaging_categories_test.dart`, `messaging_unread_test.dart`, `messaging_permissions_test.dart`, `messaging_send_content_test.dart`, `messaging_repository_test.dart`
- `test/providers/messaging_decrypt_cache_test.dart`, `test/message_reactions_test.dart`, `test/widgets/message_compose_bar_test.dart`
- `test/stage_7b_calendar_messaging_test.dart`
- **Brak** unit testów `findPending*` / swap_message_utils — **luka**

### Do dodania w Turn B

1. **Unit:** `findPendingSwapForMessage` — exact match; daty nie match → null; brak dat → fallback newest; stary wniosek + nowszy pending.  
2. **Unit:** `findPendingExceptionForMessage` — analog (`Okres:`).  
3. **Unit:** `findPendingScheduleForMessage` — przyciski tylko na newest proposal message.  
4. **Widget:** system/swap message w Zmiana grafiku → Akceptuj/Odrzuć dla drugiego rodzica → ten sam `CalendarProvider.respondToSwap` (jak dziś).  
5. **Widget:** `_openChatThread` / `_openChatCategory` z dashboardu otwierają właściwą rozmowę (bez edycji dashboard — test przez publiczne API / pump ParentDashboard).  
6. **Widget:** unread count na tabie nadal aktualizuje się.  
7. **Goldeny:** lista, rozmowa, Zmiana grafiku (pending + old swap), widths 360/390/430, textScale 1.3/2.0, **demo only**.

Pre-existing fails (**nie naprawiamy w 10**): jak Stage 9.

---

## 9) Baseline (Turn A) + po Turn B

### Turn A — `flutter analyze`

```
258 issues found. (ran in 3.5s)
```

### Turn A — `flutter test`

```
00:20 +479 -2: Some tests failed.
```

Pre-existing: `recovery_code_onboarding_test`, `cookie_consent_controller_test`.

### Turn B — `flutter analyze`

```
259 issues found. (ran in 3.5s)
```

(+1 info w compose_bar test regex — pre-existing `valid_regexps`; 0 nowych error).

### Turn B — `flutter test`

```
00:22 +501 -2: Some tests failed.

Failing tests:
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```

Nowe testy Stage 10: `swap_message_utils_test`, `stage_10_czat_contract_test`, `stage_10_czat_test` (goldeny) — **zielone**.  
Odświeżone (shared compose/Czat): `test/goldens/stage_7b/chat_*.png` — wymienić w PR jako old/new.

### Screenshots iOS

**NOT RUN** — brak sesji symulatora w tej turze. Placeholder: `docs/rebrand/screens/stage-10/README.md`.

### Backend `npm test`

**NOT RUN** — backend poza zakresem Stage 10.

---

## 10) Do następnej fazy (REPORT ONLY — nie fix)

1. **Link Kalendarz↔Czat po polskim tekście body** — zmiana copy w backendzie łamie przyciski. Docelowo: opcjonalne `requestId` w message + parsing tekstu jako fallback.  
2. **`formatPlDate` w `calendar.js` używa czasu lokalnego serwera** (`getDate`/`getMonth`); Railway = UTC. Custody `dateUtils.formatPlDate` jest UTC. Jeśli `originalDate`/`proposedDate` to „lokalna północ” źle zserializowana, treść wiadomości może mieć **dzień wcześniej** → exact match 2b fails. Sprawdzić storage.  
3. **System messages mają `senderId` = rodzic inicjujący** — liczą się jak „jego” wiadomości (`isMe` / unread). Czy zamierzone?

---

## 11) Open / poza GO stage 10

- **2a, 2c** — tylko przy `GO stage 10 z poprawkami`.  
- Ikony w E2E unlock / PDF w `thread_screen` (`Icons.picture_as_pdf_outlined`) — jeśli zostają (funkcja bez text alternative), Semantics; brief: prefer text glyphs gdzie możliwe.  
- `message_tags` kolory w `lib/config/message_tags.dart` — **nie** na ALLOWED LIST; tag widgets styling only (border/paper/radius 0), bez ruszania config kolorów DATA jeśli poza listą.

---

## 12) Plan Turn B (po GO)

1. Utwórz `rebrand/stage-10` + tag `pre-stage-10` na integration head.  
2. Part 1 visual wg briefu (ALLOWED).  
3. Part 2b + unit testy (zawsze przy `GO stage 10`).  
4. Opcjonalnie 2a/2c jeśli „z poprawkami”.  
5. Goldeny + widget contract tests.  
6. `flutter analyze` / `flutter test`; screenshoty BEFORE/AFTER → `docs/rebrand/screens/stage-10/`.  
7. PR → `rebrand/integration` (template D); merge dopiero po `MERGE OK`.

**Backend PR:** brak.
