# Stage 5e — Impact report ("Rozlicz" settle-batch + 1-hour undo)

**Turn:** B coding complete (backend tests green on localhost; app branch ready for PR) — awaiting push / AI REVIEW / MERGE OK  
**Backend tests (localhost):** `DATABASE_URL host: localhost` → `npm test` → `ℹ tests 195` / `ℹ pass 195` / `ℹ fail 0`  
**App:** branch `rebrand/stage-5e`; settle dialog + undo row; flag OFF → legacy Rozlicz list.  
**Date:** 29 Nov 2026  
**Front base:** `rebrand/integration` → branch `rebrand/stage-5e`  
**Backend base:** `origin/main` + 2 CI commits 0b → `rebrand/stage-5e-backend`  
**Order:** BACKEND PR first → APP PR. AI REVIEW GATE (B2) for both. 7-day soak (`test-rebrand-*` only).  
**LIVE Finanse:** `lib/features/finance/finance_screen.dart` (+ detail / repo / provider)  
**DEAD:** `lib/screens/finance/finance_screen.dart` (export only); `ExpenseCard` — **brak użyć** w `lib/` (tylko definicja)  
**REVIEW GATE (C12):** **TAK** (app + backend)

### GO decisions (Kinga, 29 Nov ~22:53)

1. **YES** — extract shared settle helper; old `POST …/status` behaviour + response shape unchanged (proven by contract tests).  
1b. **YES** — ALLOWED LIST edits: `schema.prisma`, `createApp.js`, `package.json`, `backend-ci.yml` (stage-only).  
2. **YES** — web shows only `settled` (no Settlement / Cofnij); web later (C18).  
3. **(a)** No notifications in 5e → follow-up „Do następnej fazy”.  
4. **(b)** Backend branch = `origin/main` + two CI commits from stage 0b.  
5. **YES** — no `settledAt`; snapshot = `status` + `hash` + `updatedAt` (+ integrity fields if any).  
6. Flag name: **`settle_batch`** (underscore); `release-backend.md` updated.  
7. settle-batch: **payer only**; undo: **either parent**.  
Tests: local Postgres only; flag default **OFF**; before merge to backend `main`: DB backup + rehearsal on a copy.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika (mobile, flaga ON):** „Rozlicz” potwierdza listę wydatków + kwotę, zapisuje rozliczenie z cofnięciem przez 1 h; w „Ostatnie operacje” widać wpis z „Cofnij”. To tylko zapis w aplikacji — bez przelewu pieniędzy. Na webie drugi rodzic widzi tylko status `settled` (bez Cofnij) — zaakceptowane.
2. **Ryzyko:** **WYSOKIE** (status wydatku, integralność/hash, nowa tabela, transakcje, flaga, undo, race).
3. **Co mogłoby się zepsuć:** podwójne rozliczenie tych samych wydatków; cofnięcie po zmianie wydatku; saldo / lista statusów; web i stare buildy muszą nadal używać starego `POST …/status`; deploy Railway przy merge backendu.
4. **Zapobieganie:** flaga `settle_batch` default OFF; istniejący settle bez zmian kształtu; lock `FOR UPDATE`; race + invariant + contract test; migracja tylko CREATE TABLE/INDEX/CONSTRAINT; backup + rehearsal przed merge; AI REVIEW GATE + 7-dniowy soak.
5. **Pytania:** zamknięte GO (1–7). Przed merge backendu: Twój backup + rehearsal.

**Railway:** merge / push backendu do `main` = **deploy na produkcję**. Przed merge 5e: backup DB + próba rollbacku (sekcja e w release-backend.md).

### Do następnej fazy

- Powiadomienia settle/undo (push lub messaging) — **odłożone** (5e = zero notyfikacji).  
- UI Settlement / Cofnij na webie — osobny plan (C18).

---

## STOP — zanim Turn B (wymaga decyzji Kingi)

### STOP A — settle jest INLINE (zgodnie z briefem: pokazać przed extract)

Dziś **nie ma** osobnej funkcji „settle”. Jedyna ścieżka:

- Route (LIVE, `origin/main` = lokalnie identyczne dla finances): `POST /api/finances/expenses/:expenseId/status` → `updateExpenseStatus` w `src/services/finances.js`
- Przy `accepted → settled`: walidacja FSM (tylko **payer**), potem `data = { status: 'settled' }` (+ opcjonalnie `note` przy innych przejściach). **Hash nie jest przeliczany.** Kolumny **`settledAt` nie ma** w `Expense`.
- Brief: *„if settle logic is inline, STOP and show Kinga before extracting it.”*

**Pytanie 1:** Czy w Turn B wolno **wyekstrahować** wspólny helper (np. `applySettleTransition` / wewnętrzna funkcja ustawiająca te same pola co dziś) używany przez stary endpoint i przez `settle-batch`, tak by stary endpoint i response shape **nie zmieniły się**?  
Bez extract batch musiałby **duplikować** logikę (ryzyko rozjazdu) albo edytować istniejący finance path poza „same function”.

### STOP B — „minimal backend diff: new files only” vs rzeczywistość repo

Żeby spełnić brief, **niezbędne** są też edycje istniejących plików (nie tylko „jeden plik + jedna linia”):

| Plik | Potrzeba |
|---|---|
| `prisma/schema.prisma` | modele `Settlement` (+ Settings/Flag + AuditLog jeśli brak) |
| `src/createApp.js` | rejestracja nowych routerów (`/api/finances/…` settle + `/api/admin/flags`) |
| `src/services/finances.js` | **tylko jeśli** Kinga OK na extract (STOP A) |
| `package.json` | skrypt `integrity:report` + ewentualnie nowe testy w `npm test` |
| `.github/workflows/backend-ci.yml` | migration whitelist + race tests vs Postgres service |

**Pytanie 1b:** Czy akceptujesz ALLOWED LIST backendu z tymi edycjami (nadal: **zero** zmiany zachowania/kształtu istniejącego settle endpointu)?

### STOP C — powiadomienia

W kodzie backendu **nie ma** istniejącej notyfikacji finance przy settle (brak calli `sendPushToUser` / wątku systemowego z `updateExpenseStatus`). Push jest używany m.in. w `/api/internal` (trial), custody/schedule → messaging.

Brief: *„If none exists for settle, list it as a question; do not add a new push type without Kinga's OK.”*

**Pytanie 3:** Co z notyfikacjami settle/undo w 5e?  
(a) **Nic** w tym stage (tylko UI + status wydatku),  
(b) reuse istniejącego push helpera z **nowym** typem `data` (wymaga OK),  
(c) tylko wiadomość w istniejącym kanale messaging (jak custody) — też nowe zachowanie.

### STOP D — web vs mobile (pytanie produktowe z briefu)

**Pytanie 2 (z briefu):** Jeśli drugi rodzic używa **tylko web** (`main` / Netlify): po batch settle z mobile zobaczy wydatki jako **`settled`** (ten sam `GET /finances/expenses`), ale **nie** zobaczy rekordu „Rozliczenie…” ani przycisku Cofnij na webie. Undo możliwe tylko z mobile (albo czekanie aż drugi rodzic na mobile). **Akceptowalne?** (C18 = web later.)

---

## 1) Git gate

### Frontend (`Coparentes-App-vol-2-main`)

- `git fetch`: OK  
- Working tree przed raportem: **czyste**  
- Checkout: `rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `rebrand/integration` | `e9174f2fce438c639666161149bec54e06d553ad` | 2026-11-29 22:43:32 +0100 | Merge pull request #20 …/rebrand/stage-5d |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |
| `origin/mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |

Divergence:

- `rebrand/integration..origin/main` => **0**  
- `rebrand/integration..origin/mobile/main` => **0**  
- `origin/main` **jest** ancestor `rebrand/integration`

**SYNC nie wymagany.** Gate Turn A (front): **OK**.

Turn B app: branch **`rebrand/stage-5e` from `rebrand/integration`**.  
**Nie** push / PR / merge do `main`.

### Backend (`coparentes-backend-main`)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/main` | `84b9b24d517ef56d9fcb94ca319b557889d1a24c` | 2026-11-22 15:13:10 +0100 | Merge pull request #2 …/feature/f2b-on-f3 |
| Local HEAD (`rebrand/stage-0b-backend`) | `35c75a3c3c2c0302217c51821d0f458334c8af89` | 2026-11-29 13:43:14 +0100 | CI: use valid setup-node… |

- Working tree: **czyste**  
- `origin/main` vs finances settle: **identyczny** z lokalnym `src/services/finances.js` / `src/routes/finances.js` (diff pusty)  
- Local ma **2 commity CI** nad `origin/main` (`4964a92`, `35c75a3`); remote branch `rebrand/stage-0b-backend` jest **gone**.

**Pytanie 4:** Branch 5e backendu: (a) od czystego `origin/main`, (b) od `origin/main` + cherry-pick / rebase commitów CI 0b (zalecane, bo race/whitelist i tak potrzebują CI Postgres)?

Turn B backend: **`rebrand/stage-5e-backend` from `origin/main`** (+ decyzja #4). PR **do `main`** (jedyny target backendu) = **deploy** — dopiero po GO + rehearsal + AI REVIEW PASS + Twoim MERGE OK.

---

## 2) Stan dzisiejszy (VERIFY z kodu)

### Backend settle (web + mobile + stare buildy)

```
Client: FinanceRepository.updateExpenseStatus
  → POST /api/finances/expenses/:expenseId/status { status: "settled", note? }
  → updateExpenseStatus({…})
  → FSM: accepted→settled tylko gdy actorUserId === paidById
  → prisma.expense.update({ status: "settled" })  // hash NIE zmieniany
  → serializeExpense (calendar.js): id, title, amount, currency, category,
       childIds, paidBy, splitRatio, date, receiptUrl, hasReceipt, status, note, hash
```

- **Integrity hash:** liczony przy **create**; przy status update **bez** recompute (testy FSM w `tests/expense-integrity.test.js` — green path settle).  
- **preSettleSnapshot (plan):** pola, które settle dziś zmienia → praktycznie **`status`** (+ automatyczny `updatedAt`). `hash` w snapshotcie = **aktualny hash wiersza** (niezmieniony przez settle). Brief wspomina `settledAt` — **w schemacie go nie ma**; nie dodajemy kolumny do `Expense` w 5e (additive Settlement only), chyba że Kinga każe inaczej (**pytanie 5**).

### App „Rozlicz” dziś (Stage 4 / 5a–5d)

- Quick action **Rozlicz** → filtr listy: `accepted` && `paidBy == viewer` (`_settleFocus`); **bez** batch API.  
- Pojedyncze settle: `ExpenseDetailView.onSettled` → `FinanceProvider.updateExpenseStatus(…, settled)`.  
- Offline: `FinanceRepository.updateExpenseStatus` przy błędzie sieci → **optymistyczny update + kolejka** `finances.updateExpenseStatus`.  
- Brief 5e: batch settle **disabled while offline (not queued)** — nowa ścieżka, bez kolejki.

### Ostatnie operacje dziś

- Sekcja III = **grupowane wydatki** (nie osobne Settlement). Wpisy „Rozliczenie z \<data\> · \<kwota\>” + Cofnij = **nowe** w 5e (gdy flaga ON).

### Flagi / admin

- W Prisma **brak** modelu Settings / FeatureFlag / AuditLog. 5e dodaje je (additive).  
- Nazwa flagi w briefie: `settle_batch`; w `release-backend.md` przykład: `settle-batch`. **Pytanie 6:** kanoniczna nazwa URL/admin: `settle_batch` czy `settle-batch`?

### Saldo vs settle (ważne dla invariant testu)

- App saldo (`accepted` ∪ `settled`, pełne `amount`) — **settle nie zmienia** signed balance.  
- Zmienia się „do oddania” / lista accepted unsettled (`earliestAcceptedUnsettledDate` tylko `accepted`).  
- Invariant briefu „balance before settle == balance after undo”: dla **signed saldo app** jest trywialnie prawdziwy; dla testu backendu trzeba zdefiniować funkcję balance (propozycja Turn B: ta sama reguła accepted∪settled **oraz** osobno assert statusów = snapshot).

---

## 3) Web impact (read-only)

| Pytanie | Odpowiedź z kodu |
|---|---|
| Czy web używa tego samego settle endpointu? | **Tak** — wspólny Flutter + `POST …/expenses/:id/status` |
| Czy 5e zmienia ten endpoint / response? | **Nie wolno** — contract test w backend PR |
| Czy zmiana app na `rebrand/stage-5e` trafia na `main`/Netlify? | **Nie** (WEB UNTOUCHABLE; PR tylko → `rebrand/integration`) |
| Czy web zobaczy settled po batch z mobile? | **Tak** — status w `Expense`; lista/detail pokażą Oddane/settled |
| Czy web zobaczy Settlement / Cofnij? | **Nie** (brak UI na `main`) — **pytanie 2** |
| Czy po undo z mobile web wróci do accepted? | **Tak** po odświeżeniu listy wydatków |

Żadnych zmian w `web/**`, `netlify.toml`, `scripts/netlify-build.sh`.

---

## 4) ALLOWED LIST

### BACKEND PR (osobne repo) — po GO + odpowiedziach STOP

**Nowe pliki (propozycja):**

- `prisma/migrations/<ts>_settlement_flags_audit/migration.sql` (+ ewentualnie foldery Prisma)
- `src/routes/finances_settle.js` (lub `settlements.js`) — settle-batch / undo / list  
- `src/services/settlement.service.js` — transakcje, lock, snapshot, idempotency  
- `src/routes/admin_flags.js` + `src/services/feature_flags.service.js` (cache ≤ 60 s, rate limit, audit)  
- `src/services/audit_log.service.js` (jeśli osobno)  
- `scripts/integrity-report.js`  
- `tests/settle-batch.test.js`  
- `tests/settle-undo.test.js`  
- `tests/settle-race.test.js` (×50 parallel w CI)  
- `tests/settle-invariant.test.js` (500 random sequences)  
- `tests/admin-flags.test.js`  
- `tests/settle-existing-contract.test.js` (stary endpoint bez zmian)

**Edycje istniejących (minimalne — wymaga #1b):**

- `prisma/schema.prisma` — `Settlement`, flag/settings, audit (nullable FKs jak w briefie)  
- `src/createApp.js` — rejestracja routerów (settle + admin)  
- `src/services/finances.js` — **tylko** extract shared settle apply (**po #1**)  
- `package.json` — `integrity:report` + wpis testów  
- `.github/workflows/backend-ci.yml` — whitelist migracji + race job  
- `docs` w backendzie **tylko jeśli** już istnieje konwencja; front `docs/rebrand/release-backend.md` — doprecyzowanie nazwy flagi po #6 (app repo, osobno)

**Zakaz:** rename/drop/type change istniejących kolumn; zmiana body/statusów istniejącego `POST …/status`; nowe push types bez #3.

### APP PR (`rebrand/stage-5e` → `rebrand/integration`) — po merge/flag soak path backendu (flaga nadal OFF domyślnie)

**Zmiana / utworzenie:**

- `lib/features/finance/finance_screen.dart` — dialog Rozlicz (liczba, total, copy 1 h); wiring batch; wpis Settlement w Ostatnie operacje + Cofnij countdown; offline disable  
- `lib/features/finance/widgets/…` — ewentualnie nowy widget wiersza Settlement / confirm dialog (nowy plik OK)  
- `lib/providers/finance_provider.dart` — metody settleBatch / listSettlements / undoSettlement (**nowe**; bez łamania `updateExpenseStatus`)  
- `lib/data/repositories/finance_repository.dart` — nowe endpointy; **bez** kolejki offline dla batch  
- `lib/data/serializers/finance_serializers.dart` (+ model Settlement w `lib/models/…`)  
- `lib/l10n/en_overlay.dart` — EN dla nowych stringów PL  
- `lib/features/finance/widgets/expense_detail_view.dart` — tylko jeśli mapowanie błędów 409/410 współdzielone (`financeStatusErrorMessage`)  
- Testy: unit/widget/golden dla nowych UI; rozszerzenie finance tests  
- `docs/rebrand/screens/stage-5e/` — BEFORE/AFTER screenshots  
- `docs/rebrand/impact-stage-5e.md` — ten plik (aktualizacja Turn B)

**Fallback gdy flaga OFF / 404:** istniejący flow (lista + per-expense `updateExpenseStatus(settled)`).

**Poza listą = violation** (wtedy STOP i pytanie).

---

## 5) Symbol usage (LIVE — co ruszamy / co woła settle dziś)

### Backend

| Symbol | Plik | Usages |
|---|---|---|
| `updateExpenseStatus` | `src/services/finances.js` | `src/routes/finances.js`; testy `expense-integrity.test.js`, `flutter-api.test.js` (jeśli) |
| `POST …/expenses/:id/status` | `src/routes/finances.js` | Flutter repo; web ten sam client |
| `serializeExpense` | `src/services/calendar.js` | finances create/list/status |
| `createIntegrityHash` | `src/utils/security.js` | create expense (nie status) |
| `Expense.status` enum | `prisma/schema.prisma` | FSM + serializers |
| `sendPushToUser` | `src/services/push.service.js` | **nie** wołany z finances dziś |

### App

| Symbol | Usages |
|---|---|
| `FinanceProvider.updateExpenseStatus` | `finance_screen`, `dispute_expense_sheet`, detail settle |
| `FinanceRepository.updateExpenseStatus` | provider; offline queue `finances.updateExpenseStatus` |
| `_settleFocus` / `onSettle` | tylko `finance_screen.dart` — dziś filtr listy |
| `ExpenseStatus.settled` | models, serializers, view_math, rows, tags, tests, demo seed |
| `financeStatusErrorMessage` | `expense_detail_view.dart`, `finance_screen.dart` |
| `OfflineSyncProvider.isOnline` | banner; **do użycia** przy disable Rozlicz batch |
| `ExpenseCard` | **DEAD** (brak call sites) — nie ruszać / nie opierać 5e |

Backend (jeśli dotyczy nowych endpointów): app client musi mapować 404 → legacy; 409/410 → PL message z nazwą wydatku.

---

## 6) Dependent tabs / features

| Obszar | Impact 5e |
|---|---|
| Start | Niski — brak |
| Czat | Brak (chyba że #3 = messaging notify) |
| Kalendarz | Brak |
| Finanse | **Główny** — Rozlicz, Ostatnie operacje, statusy |
| Dokumenty / Eksport | Brak (5f osobno) |
| Dziecko | Brak (finanse non-child) |
| Ustawienia / appearance | Brak |
| Login / onboarding / recovery | Brak |
| Demo mode & seed | Demo: batch raczej OFF / bez API; legacy settle w demo zostaje |
| Offline sync | Batch **nie** w kolejce; legacy status queue bez zmian |
| E2E encryption | Brak (finance title/note już KEY_FINANCE) |
| Push | Tylko jeśli #3 |
| English overlay | Nowe stringi |
| Analytics | Brak nowych event names bez pytania (nie dodajemy w 5e) |
| Web prod | Endpoint stary bez zmian; UI Settlement tylko na mobile branch |

---

## 7) Risk

**HIGH** — modele Settlement/flag, API contracts (nowe), DB migration, auth admin flag, expense status/hash integrity, concurrency, payments-adjacent settle, onboarding N/A.

Mitigations: flag OFF default; additive schema; contract test starego settle; race×50; invariant 500; integrity:report read-only; AI REVIEW GATE max 2 rounds; 7-day soak; rollback rehearsal.

---

## 8) Tests — pokrycie dziś / luki 5e

### Front (dziś)

- `test/finance_balance_test.dart`, `test/features/finance/finance_view_math_test.dart`, `test/rebrand_baseline/finance_baseline_test.dart`  
- `test/features/finance/finance_decision_actions_test.dart`, goldens 4 / 5a / 5b  
- **Brak** testów batch settle / undo / Settlement row

### Front (dodać w Turn B app)

- Dialog confirm (count, total, copy 1 h)  
- Offline → Rozlicz disabled  
- 404/flag OFF → legacy path  
- Settlement row + countdown label (fake clock)  
- 409/410 → PL message + refresh  
- Golden overview z wpisem Settlement (ALLOWED screens only)

### Backend (dziś)

- `tests/expense-integrity.test.js` — FSM settle  
- **Brak** Settlement / flags / race / invariant / integrity:report

### Backend (dodać — brief)

- rollback transakcji, 409, idempotency key, undo 59/61 min, other parent undo, isolation, flag OFF→404, balance/snapshot after undo, contract stary settle, race×50, invariant 500, migration whitelist CI

### Baseline Turn A (raw)

**flutter analyze:**

```
258 issues found. (ran in 3.9s)
```

(pre-existing infos/warnings; exit 0; **0 new** w tym turnie — brak zmian kodu poza tym raportem)

**flutter test:**

```
00:14 +327 -2: Some tests failed.
```

Failing (pre-existing, **nie naprawiane** w 5e Turn A):

1. `test/recovery_code_onboarding_test.dart`: `registerWorkspace: no client E2E setup, tour starts at step 2` — Expected: `<2>`  
2. `test/services/cookie_consent_controller_test.dart`: `first visit shows collapsed banner` — Expected: `true`

**backend `npm test`:** **NOT RUN** — `DATABASE_URL` **unset** w shellu; **nie** czytamy `.env` (safety). Przed jakimkolwiek `npm test` / migrate w Turn B: wypisać **host** URL (localhost / CI Postgres only) albo STOP.

---

## 9) Kolejne pytania (domknięcie GO)

1. **Extract** inline settle do shared helper? (STOP A) — **TAK/NIE**  
1b. ALLOWED LIST z edycją `schema.prisma` / `createApp.js` / CI / `package.json`? — **TAK/NIE**  
2. Web bez Settlement/Cofnij — akceptowalne? — **TAK/NIE**  
3. Notyfikacje: **a nic / b nowy push / c messaging**?  
4. Backend branch: pure `origin/main` vs + CI 0b commits?  
5. Trzymać się braku `settledAt` na Expense (snapshot tylko `status`+`hash`+`updatedAt`)? — **TAK/NIE**  
6. Nazwa flagi: `settle_batch` vs `settle-batch`?  
7. Kto może wywołać settle-batch: tylko **payer** (jak dziś i jak filtr UI), czy dowolny parent z listą ID? (brief: client sends IDs it showed — UI dziś = accepted & paidBy viewer)

---

## 10) Plan po GO (bez kodu teraz)

1. Kinga odpowiada na pytania 1–7.  
2. Turn B **backend** first na ALLOWED LIST → testy → AI REVIEW GATE → backup/rehearsal → MERGE OK → flag OFF.  
3. Turn B **app** → PR → `rebrand/integration` → AI REVIEW GATE → MERGE OK.  
4. Flag ON tylko dla `test-rebrand-*` → 7-day soak (2 osoby) + daily `integrity:report`.  
5. ON for everyone dopiero po Stage 9 / Twojej decyzji (C14).

Tag rollback app: `pre-stage-5e` na head `rebrand/integration` **przed** merge app PR (Turn B).
