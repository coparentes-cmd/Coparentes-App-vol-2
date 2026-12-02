# Stage 5b — Impact report (Split options: VERIFY + presentation)

**Turn:** B complete (awaiting push / PR / MERGE OK)  
**Date:** 29 Nov 2026  
**Branch:** `rebrand/stage-5b` from `rebrand/integration` (`cb23c09…`)  
**Rollback tag:** `pre-stage-5b` → `cb23c09…`  
**LIVE Finanse add:** `lib/features/finance/widgets/add_expense_sheet.dart` (via `finance_screen.dart`)  
**DEAD:** `lib/screens/finance/finance_screen.dart` (export only — nie ruszamy)  
**Backend:** brak PR

### GO decisions (Kinga, 29 Nov ~21:39)

1. Restyle → dropdown + live preview „Twoja część / część \<imię\>”.
2. **Zostawiamy obecne etykiety** presetów: `50/50`, `70/30`, `80/20`, `100/0` (ratios ratio **bez zmian**, w tym `100/0` = `1.0`).
3. **Nie** dodajemy presetu `0.0` / „ja 100%” w tym stage.
4. Dropdown wzorowany na istniejącym `_FilterDropdown` w `finance_screen.dart` (brand tokens).

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** przy nowym wydatku podział to dropdown (te same 4 opcje) + podgląd złotówek „Twoja część / część \<imię\>”.
2. **Ryzyko:** **NISKIE** — presentation only; bez API / salda / zmiany ratio.
3. **Co mogłoby się zepsuć:** overflow dropdownu, złe kwoty w preview, golden regress.
4. **Zapobieganie:** te same `_splitPresets`; preview z `amount * splitRatio`; widget + goldeny.
5. **Pytania:** zamknięte decyzją GO (etykiety zostają).

Backend: Stage 5b **nie** rusza backendu. Railway auto-deploy: **nie dotyczy**. (Gdyby kiedyś był PR backend `main` = deploy — `docs/rebrand/release-backend.md`.)

**REVIEW GATE (C12):** **NIE** — Turn A nie znalazł wymogu zmiany logiki salda / API. Tylko decyzja produktowa o etykiecie 0.0 / 1.0.

---

## 1) Git gate

- `git fetch`: OK  
- Working tree: **czyste**  
- Checkout Turn A: `rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `rebrand/integration` | `cb23c09fefbd544cb10b28b86a3067006326dd8d` | 2026-11-29 21:05:53 +0100 | Merge pull request #18 …/rebrand/stage-5a |
| `main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |
| `mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |

Divergence:

- `rebrand/integration..main` => **0**
- `rebrand/integration..mobile/main` => **0**

(`main` / `mobile/main` są ancestorami integration.)

**SYNC nie wymagany.** Gate Turn A: **OK**.

Turn B utworzy **`rebrand/stage-5b` from `rebrand/integration`**.

iOS build: worktree poza Desktop (codesign)  
`~/development/Coparentes-App-stage-5b-verify` @ `cb23c09` (detached).

---

## 2) VERIFY — iOS simulator (C5)

**Środowisko:** Coparentes F1 iPhone (iOS 27.2 sim) · demo **Anna — matka** · build z `rebrand/integration`.

### Co działa (potwierdzone na urządzeniu / semantyce)

| Krok | Wynik |
|---|---|
| Start → Tryb demo → Anna | OK |
| Tab Finanse → „Dodaj” / + | Otwiera `AddExpenseSheet` („Nowy wydatek”) |
| Widoczne preset chipy | **50/50**, **70/30**, **80/20**, **100/0** |
| Etykieta sekcji | „Podział kosztów (**udział drugiego rodzica**)” |
| Ścieżka kodu split | **wspólna** — w `add_expense_sheet.dart` **brak** `kIsWeb` / `dart:html` |
| OCR w tym samym sheet | `kIsWeb` tylko przy **źródle** kamery/galerii w `finance_screen.dart` — **nie** dotyczy pickera podziału |

Dowody UI: screenshoty lokalne  
`/tmp/stage5b-verify/01-launch.png`, `02-after-demo.png`, `03-finance.png`, `04-add-sheet.png`  
(nie commitowane — Turn A tylko ten raport).

### Czego nie ma w UI dziś

| Element | Status |
|---|---|
| Preset **0/100** / `splitRatio: 0.0` | **BRAK** w `_splitPresets` |
| Live preview „Twoja część / część \<imię\>” w add-sheet | **BRAK** (jest w **detail**: `expense_detail_view.dart`) |
| Dropdown (jak mock `finanse-E.html`) | **BRAK** — są `ChoiceChip` |

### Co nie zostało domknięte w UI automation

Wypełnienie pól `TextField` przez Device Hub AX **nie trzyma wartości** (Flutter TextField).  
Pełny zapis 4 wydatków „palcem” na sim **NOT RUN** do końca.

**Kompensacja z kodu + probe:**

1. Presety → `_splitRatio` → `Expense.splitRatio` w `_saveExpense` (ten sam plik, bez gałęzi web).
2. Ephemeral probe (usunięty po teście): saldo **identyczne** dla `splitRatio` **0.0 / 0.5 / 1.0** (pełna kwota) — **All tests passed**.
3. Istniejące `test/finance_balance_test.dart` + `finance_view_math.dart` **ignorują** `splitRatio` przy saldzie (używają `Expense.amount`).

### Demo vs zapis na API (ważne)

- Demo seed: `FinanceProvider.initializeSampleData()` — lokalnie, bez API.
- Nowy wydatek: `FinanceRepository.createExpense` → `POST /finances/expenses`.
- Offline fallback tylko gdy `isNetworkError` = **nie** `ApiException` (`app_api_client.dart`).
- W demo **nie ma** tokenu → typowy wynik to **ApiException (np. 401)** → **bez** offline → snackbar „Nie udało się zapisać wydatku.”

**Wniosek C5:** picker podziału na iOS **jest** (ten sam kod co web).  
**Zapis nowego wydatku w samym demo** może **nie** przejść (auth), niezależnie od split — to nie blokuje restyle pickera; do smoke zapisu lepiej **fake test family** `test-rebrand-*` (pytanie 3).

---

## 3) Saldo a 0.0 / 1.0 (existing tests + probe)

### Reguła LIVE (Stage 4, bez zmian)

- Saldo / „kto zapłacił”: **pełne** `Expense.amount` dla `accepted` ∪ `settled`.
- `Expense.amountDue` = `amount * splitRatio` = **udział drugiego rodzica** (preview w detail/card) — **nie** wchodzi do salda.

### Existing tests

`test/finance_balance_test.dart` — wszystkie fixture’y z domyślnym `splitRatio: 0.5`; **żaden** test nie wariuje 0.0/1.0, ale licznik i tak nie czyta `splitRatio`.

`test/features/finance/finance_view_math_test.dart` — `rowBalanceEffect` / `sumCountingRowEffects` używają `expense.amount`.

### Probe (Turn A, plik tymczasowy usunięty)

Dla accepted Kinga 500 + Łukasz 1100 przy `splitRatio` ∈ {0.0, 0.5, 1.0}:

- `paidByA` / `paidByB` / `netBalance.amount` (**600**) — **bez zmian**.

**Wniosek:** backend `min(0).max(1)` + saldo niezależne od ratio → **dodanie presetu 0.0 nie wymaga zmiany logiki salda**.  
**Ale** semantyka etykiety 0.0 vs 1.0 musi być zgodna z LIVE (patrz pytania).

---

## 4) Backend (read-only)

Repo: `/Users/kingastaszewska/Desktop/coparentes-backend-main`  
`src/routes/finances.js` → `POST /expenses`:

```js
splitRatio: z.number().min(0).max(1)
```

→ **0.0 i 1.0 są dozwolone**.  
Testy backendu używają głównie `0.5` — brak osobnego testu 0/1, ale Zod już akceptuje.

Railway: merge backend `main` = deploy — **nie dotyczy 5b** (brak PR backend).

---

## 5) Semantyka LIVE vs mock vs brief (KRYTYCZNE)

| Źródło | Znaczenie liczby | „100% płacący” | „100% drugi rodzic” |
|---|---|---|---|
| **LIVE** etykieta + `amountDue` | `splitRatio` = **udział drugiego** | powinno być **0.0** | powinno być **1.0** (chip **100/0**) |
| **Mock** `finanse-E.html` `SPLITS` | % **płacącego** | **100** | **0** |
| **Brief Stage 5b** | „100% płacący = 1.0, 100% drugi = 0.0” | **1.0** | **0.0** |

Dziś w appce chip **100/0** = `ratio: 1.0` przy etykiecie „udział drugiego rodzica” → to jest **100% drugiego / 0% płacącego**, nie „100% płacący”.

**Bez decyzji Kingi nie dodaję 0.0** (STOP z briefu przy niejasności mapowania). Restyle samych 4 presetów jest OK.

---

## 6) ALLOWED LIST (Turn B)

Tylko po `GO stage 5b` + odpowiedziach na pytania:

| Path | Action / scope |
|---|---|
| `lib/features/finance/widgets/add_expense_sheet.dart` | Restyle pickera podziału → dropdown + live preview „Twoja część / część \<imię\>”; ewent. +1 preset **tylko** po decyzji semantyki; **bez** zmian `_saveExpense` / API / salda |
| `lib/features/finance/widgets/*.dart` (nowe, max 1) | Opcjonalny mały widget pickera/preview, jeśli nie mieszczą się czysto w sheet |
| `lib/l10n/en_overlay.dart` | EN dla nowych stringów PL (preview / opcje dropdown) |
| `test/goldens/stage_5b_*` + `test/goldens/stage_5b/**` | Goldeny add-sheet z pickerem (360/390/430 + ts 1.3/2.0) + manifest |
| `test/features/finance/**` (nowe widget testy) | Widoczność opcji; wybór ustawia `splitRatio`; preview kwot; brak asercji salda do zmiany |
| `integration_test/screenshots_test.dart` | Tylko jeśli trzeba dojść do add-sheet w BEFORE/AFTER |
| `docs/rebrand/impact-stage-5b.md` | Ten raport + raw summaries po Turn B |

**Must stay green unchanged (logika):**

- `lib/providers/finance_provider.dart` (saldo / paidTotals)
- `lib/features/finance/finance_view_math.dart`
- `lib/models/finance.dart` (`amountDue` formula)
- `lib/data/repositories/finance_repository.dart` / serializers
- Backend — **zero** PR
- `test/finance_balance_test.dart` asercje — **bez zmian**

**Poza listą = violation.**

---

## 7) Symbol usages (LIVE only)

| Symbol | Definicja | Usages |
|---|---|---|
| `AddExpenseSheet` / `AddExpenseSheetState` | `add_expense_sheet.dart` | `finance_screen.dart` (showModalBottomSheet) |
| `_splitPresets` | `add_expense_sheet.dart` | tylko ten plik (UI) |
| `_splitRatio` | state w sheet | `_saveExpense` → `Expense.splitRatio` |
| `Expense.splitRatio` / `amountDue` | `lib/models/finance.dart` | serializers, repo POST, detail/card preview, demo seed |
| `paidTotalsForParents` / `netBalanceBetweenParents` | `finance_provider.dart` | finance_screen, tests — **nie** używają splitRatio |
| `rowBalanceEffect` | `finance_view_math.dart` | overview row effects — **nie** używa splitRatio |
| Strings `Podział kosztów…`, `Twoja część`, `Część drugiego rodzica` | PL + `en_overlay.dart` | sheet / detail |
| Backend `splitRatio` Zod | `coparentes-backend-main/src/routes/finances.js` | create expense |

---

## 8) Web impact

- Praca tylko na `rebrand/stage-5b` → PR do `rebrand/integration`.
- **Nic nie idzie na `main` / Netlify.**
- Ten sam widget jest na web; restyle presentation **pojawi się też na web po przyszłym SYNC** — OK przy C5 („same code”). Bez zmiany kontraktu API.
- Pytanie: czy preview/dropdown ma wyglądać inaczej na web? (domyślnie: nie — shared UI).

---

## 9) Dependent tabs / features

| Area | Impact |
|---|---|
| Start | brak |
| Czat | brak |
| Kalendarz | brak |
| Finanse | add-sheet picker + preview; detail preview bez zmian logiki |
| Dokumenty/Eksport | brak |
| Dziecko | brak |
| Ustawienia | brak |
| login / onboarding / recovery | brak |
| demo mode & seed | seed nadal 0.5; zapis nowego w demo nadal zależny od API (osobny temat) |
| offline sync | `createExpense` offline path **bez zmian** |
| E2E encryption | brak |
| push | brak |
| English overlay | nowe klucze jeśli dodamy stringi |
| analytics | brak nowych eventów |

---

## 10) Risk

**LOW** — presentation-only restyle istniejących 4 presetów + preview.  
**MEDIUM** — jeśli dodajemy 0.0 / zmieniamy etykiety 100/0 bez jasnej semantyki (myłące UX; nadal bez salda).  
**HIGH** — nie planujemy (brak API/DB/auth/balance).

---

## 11) Tests — baseline + gaps

### Turn A baseline (raw)

**`flutter analyze`:**

```
257 issues found. (ran in 5.9s)
```

- `error •`: **0**
- `warning •`: **162** (pre-existing; nie naprawiane)

**`flutter test`:**

```
00:14 +314 -2: Some tests failed.
```

Failing (pre-existing, same as Stage 5a):

1. `test/recovery_code_onboarding_test.dart`: registerWorkspace: no client E2E setup, tour starts at step 2  
2. `test/services/cookie_consent_controller_test.dart`: first visit shows collapsed banner  

**Finance balance / view math (subset):** All tests passed.

**Backend `npm test`:** NOT RUN (backend nietknięty).

### Gaps do wypełnienia w Turn B

- Widget: wybór każdej opcji dropdown → `splitRatio`; preview kwot przy zmianie amount/preset.
- Goldeny Stage 5b add-sheet (wymiary + text scale).
- Lista w PR każdej zmienionej asercji (tylko visual/string).

---

## 12) Pytania do Kingi (numerowane)

1. **Semantyka:** trzymajemy LIVE „`splitRatio` = udział **drugiego** rodzica” (chip 100/0 = 1.0 = 100% Marka), czy odwracamy pod mock/brief („100% płacący = 1.0”)?  
2. **Brakujący preset 0.0:** dodać jako „0/100” / „100% płacący” przy LIVE (ratio **0.0**), **nie dodawać**, czy najpierw poprawić etykiety istniejących chipów?  
3. **Smoke zapisu:** Turn B wystarczy restyle + widget/golden, czy chcesz też ręczne dodanie na **test-rebrand-*** (demo może nie zapisać przez brak auth)?  
4. **Preview copy:** „Twoja część / część \<imię\>” (mock) vs detail dziś „Część drugiego rodzica” — które w add-sheet?  
5. **Dropdown opcje:** zostawić tylko obecne 4 (50/50, 70/30, 80/20, 100/0), czy dokładać mockowe 60/40, 40/60, 30/70 (same wspólne `splitRatio`, bez backend change)?

---

## 13) Proponowany Turn B (po GO + odpowiedziach)

1. Branch `rebrand/stage-5b` from `rebrand/integration`; tag `pre-stage-5b` przed merge.  
2. Restyle pickera → dropdown + live preview (brand tokens, radius 0, terracotta na CTA sheet bez zmian logiki).  
3. Preset 0.0 **tylko** wg odpowiedzi 1–2.  
4. EN overlay + widget/golden tests.  
5. Screenshots BEFORE/AFTER (demo) w `docs/rebrand/screens/stage-5b/`.  
6. PR → `rebrand/integration` (template); merge dopiero po `MERGE OK`.

**C12 REVIEW GATE:** nie wymagany dla presentation-only.

---

## 14) Turn B — raw summaries

### `flutter analyze`
```
258 issues found. (ran in 3.8s)
```
- `error •`: **0**
- +1 info vs Turn A 257 (pre-existing `use_key_in_widget_constructors` on `AddExpenseSheet` still listed; no new errors)

### `flutter test`
```
00:16 +322 -2: Some tests failed.
```
Failing (unchanged pre-existing):
1. `test/recovery_code_onboarding_test.dart`: registerWorkspace…
2. `test/services/cookie_consent_controller_test.dart`: first visit shows collapsed banner

New green: `expense_split_selector_test` (3) + `stage_5b_split_selector_test` goldens (5) → **+8** vs Turn A 314.

### Goldens updated (ALLOWED LIST only)
- `test/goldens/stage_5b/add_expense_split_{360,390,430,390_ts13,390_ts20}.png`

### Screenshots `integration_test/screenshots_test.dart`
**NOT RUN** — Device Hub AX cannot reliably type into Flutter `TextField`; Turn A already captured add-sheet BEFORE (chips) under `/tmp/stage5b-verify/04-add-sheet.png`. AFTER evidence = Stage 5b goldens above.

### Backend
NOT RUN (no backend change).

### Changed / added assertions (for PR)
- New widget tests: preset labels present; `100/0` → ratio `1.0`; preview złotówki for 50/50 and 100/0; amount change updates preview.
- No edits to `test/finance_balance_test.dart` assertions.

---

## 15) Next for Kinga

1. Review goldens / PR.
2. Write **MERGE OK** when ready (CI green).
3. Optional later: rename `100/0` → „ja 100%” with `splitRatio: 0.0` (osobna decyzja).
