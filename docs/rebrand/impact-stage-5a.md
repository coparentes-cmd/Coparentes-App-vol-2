# Stage 5a — Impact report ("Do decyzji" inline actions)

**Turn:** B complete (awaiting commit / PR / MERGE OK)  
**Date:** 29 Nov 2026  
**Branch:** `rebrand/stage-5a` from `rebrand/integration` (`3dc9488c…`)  
**Rollback tag:** `pre-stage-5a` → `3dc9488c…`  
**LIVE Finanse:** `lib/features/finance/finance_screen.dart`  
**DEAD:** `lib/screens/finance/finance_screen.dart` (export only — nie ruszamy); `ExpenseCard` (`expense_card.dart`) — brak call sites po Stage 4  
**Backend:** brak PR (istniejące endpointy)

### GO decisions (Kinga, 29 Nov)

1. Moje pending: **(A)** osobny wiersz na każdy wydatek + waiting (zgodnie z instrukcją Stage 5a / guidelines §8.7).
2. Copy waiting: **„Oczekuje na akceptację od \<imię\>”** (jak detail).
3. `en_overlay.dart` na ALLOWED LIST — **tak** (klucz już istniał — **zero diff** w pliku).
4. Tap wiersza nadal otwiera detail — **tak**.
5. Observer / read-only: **ukryć** przyciski na overview; detail nie ruszamy.
6. Goldeny: nowe **Stage 5a** + update Stage 4 overview/list (regresja po inline actions + Wrap who-paid).

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** w sekcji „I. Do decyzji” na przeglądzie Finansów pojawią się przyciski **Akceptuj** / **Oznacz jako sporny** przy wydatkach od drugiego rodzica; przy Twoich pending — tekst **„czeka na akceptację \<imię\>”** (bez nowych API).
2. **Ryzyko:** **ŚREDNIE** — status wydatku zmienia się tymi samymi metodami co detail; bez zmian modelu/API/provider.
3. **Co mogłoby się zepsuć:** złe pokazanie przycisków (np. przy własnym pending), brak reason przy sporze, overflow przycisków na wąskim ekranie, regresja goldenów overview.
4. **Zapobieganie:** tylko `canRespondToExpense` / `isAwaitingOtherParent` + istniejący `DisputeExpenseSheet` + `updateExpenseStatus`; widget/golden testy Stage 5a; balance/baseline bez edycji asercji.
5. **Pytania do Kingi (poniżej, numerowane)** — bez odpowiedzi nie startuję Turn B poza domyślnymi z briefu.

Backend: Stage 5a **nie** rusza backendu. Railway auto-deploy: **nie dotyczy** (brak PR backend). (Gdyby kiedyś był: merge backend `main` = deploy — `docs/rebrand/release-backend.md`.)

---

## 1) Git gate

- `git fetch`: OK  
- Working tree: **czyste** (po usunięciu 26 untracked duplikatów iCloud `* 2.*`)  
- Checkout Turn A: `rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `rebrand/integration` | `3dc9488c00aa7b80c9c3cbf8e4f1941cb6a682f3` | 2026-11-29 20:09:37 +0100 | Merge pull request #17 …/rebrand/stage-4 |
| `main` | `ec295c7406afa584811843501f21766b57008f80` | 2026-11-12 09:16:41 +0100 | Use Poppins and Inter on the login screen only. |
| `mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |

Divergence:

- `rebrand/integration..main` => **0**
- `rebrand/integration..mobile/main` => **0**

(`main` / `mobile/main` są ancestorami integration.)

**SYNC nie wymagany.** Gate Turn A: **OK**.

Turn B utworzy **`rebrand/stage-5a` from `rebrand/integration`**.

---

## 2) Stan dziś (LIVE kod)

### Overview „I. Do decyzji” (`finance_screen.dart` → `_buildOverview`)

- `pendingToMe` = `finance.canRespondToExpense(e, user.id)` → wiersze `FinanceExpenseRow` **bez** przycisków; `onTap` → detail.
- `pendingMine` = `finance.isAwaitingOtherParent(e, user.id)` → **tylko zbiorczy tekst**  
  `"1 Twój wydatek czeka na akceptację"` / `"N Twoje wydatki czekają na akceptację"` — **bez** imienia drugiego rodzica, **bez** osobnych wierszy.

### Akcje Accept / Spór już istnieją (poza overview)

| Miejsce | Akceptuj | Spór | Waiting text |
|---|---|---|---|
| `ExpenseDetailView` (**LIVE**, detail pane) | Tak → `updateExpenseStatus(…, accepted)` | Tak → `_showDisputeSheet` → `DisputeExpenseSheet` (reason required) | `"Oczekuje na akceptację od" + imię` |
| `ExpenseCard` | Tak | Tak („Spór”) | Tak |
| `ExpenseCard` call sites w `lib/` | **BRAK** (DEAD po Stage 4) | — | — |

### Provider / API (READ-ONLY w 5a)

- `FinanceProvider.canRespondToExpense` / `isAwaitingOtherParent` / `updateExpenseStatus`
- Repo: `POST /finances/expenses/:expenseId/status` (`FinanceRepository.updateExpenseStatus`)
- Backend FSM (`coparentes-backend-main` `src/services/finances.js`): pending→accepted/disputed **tylko non-payer**; note opcjonalne w API, sheet wymaga reason UI-side

### Offline (ważne)

- W `lib/features/finance/**` **brak** `isOnline` / disable Accept/Dispute.
- `FinanceRepository.updateExpenseStatus` przy błędzie sieci: **optymistyczny update + kolejka** `finances.updateExpenseStatus`.
- Brief: *„Disable while offline if the existing actions are disabled offline.”*  
  **Wniosek z kodu:** istniejące akcje **nie** są wyłączane offline → Stage 5a **nie** dodaje disable offline (mirror detail).

### Demo seed (parent A)

- `exp_006` pending, paidBy B → **Do decyzji / do mnie** (przyciski)
- `exp_001` pending, paidBy A → **moje pending** (waiting)
- Drugi rodzic demo: **Marek** (`user_demo_parent_b`)

### Precedence copy (C3 + brief vs mock)

- Brief Stage 5a + detail LIVE: **„Oznacz jako sporny”** + sheet z powodem.
- Mock HTML: przycisk **„Odrzuć”** (bez sheetu).
- §14 **C3**: status label **„Sporny”** (nie „Odrzucony”).
- **Propozycja Turn B:** brief + C3 + istniejący sheet — **nie** „Odrzuć” z mocka.

---

## 3) ALLOWED LIST (Turn B)

Tylko te ścieżki wolno tworzyć/zmieniać (po `GO stage 5a` + odpowiedziach):

| Path | Action / scope |
|---|---|
| `lib/features/finance/finance_screen.dart` | Wiring sekcji „Do decyzji”: Accept / dispute sheet / waiting copy; te same handlery co detail (`updateExpenseStatus`, `_showDisputeSheet`); **bez** zmian API `FinanceProvider` |
| `lib/features/finance/widgets/finance_expense_row.dart` | Opcjonalne sloty: inline actions (Accept primary terracotta, Sporny secondary) **albo** waiting line; nie psuć list/III (callbacki opcjonalne, default jak dziś) |
| `lib/features/finance/widgets/*.dart` (nowe, max 1–2) | Np. `finance_decision_actions.dart` — tylko UI przycisków/waiting pod overview, jeśli nie mieszczą się czysto w row |
| `lib/features/finance/widgets/dispute_expense_sheet.dart` | **Tylko jeśli** trzeba drobnego restyle/hooka pod wywołanie z overview — logika reason required **bez zmian**; preferowane: zero diff, tylko reuse |
| `lib/l10n/en_overlay.dart` | EN dla nowego stringa waiting (`czeka na akceptację` + imię) jeśli dodamy PL poza istniejącymi kluczami |
| `test/goldens/stage_5a_*` + `test/goldens/stage_5a/**` | Goldeny overview z widoczną sekcją Do decyzji (360/390/430 + ts 1.3/2.0) + manifest |
| `test/features/finance/**` (nowe widget testy) | Widoczność Accept/Sporny tylko gdy `canRespond`; waiting gdy awaiting; tap Sporny otwiera sheet; Accept woła status (mock/provider) |
| `test/goldens/stage_4_finance_test.dart` / `test/goldens/stage_4/**` | **Tylko jeśli** istniejący overview golden psuje się przez nowe przyciski w demo seed — update + wpis w PR (old/new); nie ruszamy asercji balance |
| `integration_test/screenshots_test.dart` | **Tylko jeśli** selektor/nawigacja do Finanse overview wymaga dopięcia pod screenshot BEFORE/AFTER |
| `docs/rebrand/impact-stage-5a.md` | Ten raport + raw summaries po Turn B |

**Must stay green unchanged (logika):**

- `test/finance_balance_test.dart` — **zero** zmian asercji / setupu
- `test/rebrand_baseline/finance_baseline_test.dart` — **zero** zmian asercji / setupu

**Read-only (używamy, nie edytujemy w 5a):**

- `lib/providers/finance_provider.dart` (+ `canRespondToExpense`, `isAwaitingOtherParent`, `updateExpenseStatus`, demo seed)
- `lib/data/repositories/finance_repository.dart`, serializers, backend routes/services
- `lib/models/finance.dart` / `ExpenseStatus`
- `lib/features/finance/widgets/expense_detail_view.dart` (już ma akcje — **nie trzeba** zmieniać, chyba że GO każe ujednolicić copy waiting)
- `lib/features/finance/widgets/expense_card.dart` (DEAD)
- `lib/screens/finance/finance_screen.dart` (DEAD export)
- `lib/theme/brand_tokens.dart` / `brand_text.dart` (używamy, nie zmieniamy)
- Start / calendar / messaging / auth / E2E

**Poza listą = violation.**

---

## 4) Symbol inventory (LIVE) + usages

### LIVE vs DEAD

| File / symbol | Status | Call sites |
|---|---|---|
| `FinanceScreen` / `_buildOverview` | LIVE | `parent_dashboard` via DEAD export |
| `FinanceExpenseRow` | LIVE | overview Do decyzji; III operacje; list pane |
| `ExpenseDetailView` | LIVE | detail pane only |
| `_showDisputeSheet` / `DisputeExpenseSheet` | LIVE | detail (i po 5a: overview) |
| `ExpenseCard` | DEAD | brak `ExpenseCard(` poza definicją |

### Symbole, które Turn B zmieni / rozszerzy

| Symbol | Zmiana | Usages do zachowania |
|---|---|---|
| `_buildOverview` pending block (~L286–413) | Dodać actions + waiting z imieniem | Tylko overview |
| `FinanceExpenseRow` ctor | Opcjonalne `onAccept` / `onDispute` / `waitingLabel` / `actionsEnabled` | Call sites list + III: **bez** nowych props = jak dziś |
| `_showDisputeSheet` | Reuse z overview | detail + overview |
| Accept handler | Skopiować wzorzec z `_buildDetail` `onAccept` (snack + `updateExpenseStatus` + `financeStatusErrorMessage`) | Nie zmieniać sygnatury providera |
| Stringi PL w `context.tr(...)` | Nowy/uzupełniony waiting; istniejące `Akceptuj`, `Oznacz jako sporny` | `en_overlay.dart` |
| `canRespondToExpense` / `isAwaitingOtherParent` | **bez zmian** — tylko call | provider + detail + (po 5a) overview |
| `updateExpenseStatus` | **bez zmian** | provider → repo → `POST …/status` |

### Backend (read-only, kontrakt potwierdzony)

- `POST /finances/expenses/:expenseId/status` body `{ status, note? }` — bez zmian kształtu.
- Web na `main` korzysta z tego samego API; Stage 5a **nie** merguje do `main`.

---

## 5) Web impact

- Praca tylko na `rebrand/stage-5a` → PR → `rebrand/integration`.
- **Nic nie trafia na `main` / Netlify.**
- Współdzielony kod Flutter: zmiana overview jest w shared `lib/features/finance/**` — na web w buildzie z `main` **nie** będzie, dopóki nie ma SYNC/rebrand web plan (C1/C18).
- Pytanie web: **brak** wymaganej zmiany web-only; nie robimy nic na web.

---

## 6) Dependent tabs / features

| Area | Impact |
|---|---|
| Start | Brak (snapshot poza listą) |
| Czat / Kalendarz / Dokumenty / Eksport / Dziecko | Brak |
| Finanse overview | **Tak** — sekcja I |
| Finanse list / III rows | Tylko jeśli zmienimy `FinanceExpenseRow` — props opcjonalne, default bez actions |
| Finanse detail | Bez zmian (akcje zostają reachable) |
| Ustawienia / appearance | Brak |
| Login / register / onboarding / recovery | Brak |
| Demo seed | Używamy istniejącego (exp_001 / exp_006) — **nie** zmieniamy seedu bez GO |
| Offline sync | Mirror: akcje nadal działają przez kolejkę repo (jak detail) |
| E2E encryption | Brak |
| Push | Brak |
| English overlay | Tak — nowe/uzupełnione klucze |
| Analytics event names | Brak `AnalyticsService` w finance — **nie** dodajemy event names |

---

## 7) Risk level

**MEDIUM (ŚREDNIE).**

- Nie zmieniamy modeli, serializerów, DB, auth, hash, API shape.
- Dotykamy UI, które wywołuje **istniejącą** ścieżkę zmiany statusu (obszar HIGH), więc gating musi być 1:1 z `canRespondToExpense` + dispute sheet z reason.
- Mitigacja: zero nowych endpointów; observer `isReadOnly` bez przycisków; testy widget + goldeny.

---

## 8) Tests — coverage & gaps

### Istniejące (nie edytować asercji logiki)

- `test/finance_balance_test.dart`
- `test/rebrand_baseline/finance_baseline_test.dart`
- `test/features/finance/finance_view_math_test.dart`
- `test/goldens/stage_4_finance_test.dart` (overview bez inline actions dziś)

### Braki → wypełnimy w 5a

1. Widget: pending od drugiego rodzica → `Akceptuj` + `Oznacz jako sporny` widoczne; własne pending → brak tych przycisków + waiting z imieniem.
2. Sporny → pokazuje istniejący sheet; submit bez reason → istniejący snack „Podaj powód sporu.”
3. Accept → wywołanie `updateExpenseStatus(…, accepted)` (mock repository / provider spy).
4. `isReadOnly` / observer → brak przycisków.
5. Goldeny Stage 5a overview (widths + textScale) z sekcją Do decyzji.
6. Lista zmienionych/asercji w PR.

---

## 9) Baseline (Turn A) → Turn B raw

### Turn A `flutter analyze`

```
257 issues found. (ran in 4.4s)
```

### Turn B `flutter analyze`

```
257 issues found. (ran in 3.1s)
```

**0 new issues.**

### Turn A `flutter test`

```
00:12 +304 -2: Some tests failed.
```

### Turn B `flutter test`

```
00:13 +314 -2: Some tests failed.

Failing tests:
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```

(+10 vs Turn A = nowe Stage 5a widget/golden testy). Te same 2 pre-existing failures — **nie naprawiane**.

### Backend `npm test`

**NOT RUN** — Stage 5a nie rusza backendu.

### Screenshots `integration_test/screenshots_test.dart`

**NOT RUN** — wymaga iOS simulator (iPhone 15); do odpalenia przed PR / SIMULATOR CHECK Kingi. Docelowo: `docs/rebrand/screens/stage-5a/` BEFORE (integration) / AFTER (stage-5a).

---

## 10) Turn B — zrobione

1. Tag `pre-stage-5a` = `3dc9488c…`; branch `rebrand/stage-5a`.
2. Overview Do decyzji: **Akceptuj** (primary) + **Oznacz jako sporny** → istniejący `DisputeExpenseSheet`; Accept → `_acceptExpense` → `updateExpenseStatus(accepted)`.
3. Own pending: osobny wiersz + „Oczekuje na akceptację od \<imię\>”.
4. Offline: bez disable (mirror detail / repo queue).
5. Observer: brak przycisków (`isReadOnly`).
6. Who-paid legend: `Row` → `Wrap` (naprawa overflow ~81px na wąskim ekranie — plik na ALLOWED LIST).
7. Testy: `finance_decision_actions_test.dart` + goldeny Stage 5a; zaktualizowane Stage 4 overview/list PNGs.
8. Commit / PR — **czekają na prośbę Kingi** (reguła no-commit-unless-asked).

### Zmienione / dodane asercje (lista do PR)

- `test/features/finance/finance_decision_actions_test.dart` (**NOWY**): Accept+Sporny widoczne; waiting z imieniem; Sporny → sheet; Accept callback; waiting bez przycisków; observer bez przycisków.
- Goldeny Stage 5a (**NOWE**): `finance_decision_{360,390,430,390_ts13,390_ts20}.png`
- Goldeny Stage 4 (**UPDATE** obrazków overview/list po inline actions + Wrap) — old/new w PR.

---

## 11) Pytania — zamknięte GO (29 Nov)

1. A (osobny wiersz).
2. „Oczekuje na akceptację od \<imię\>”.
3. en_overlay na liście — tak (bez diff).
4. Tap → detail — tak.
5. Observer: ukryj przyciski — tak.
6. Stage 5a + update Stage 4 gdy regresja — zrobione.
