# Stage 4 — Impact report (Finance VISUAL, direction E)

**Turn:** B complete (awaiting PR / MERGE OK)  
**Date:** 29 Nov 2026  
**Branch:** `rebrand/stage-4` from `origin/rebrand/integration` (`8b1d5ea…`)  
**Rollback tag:** `pre-stage-4` → `8b1d5ea…`  
**Mock-ups:** `docs/rebrand/mockups/finanse-rozliczenia-E.png` + `docs/rebrand/mockups/finanse-E.html`  
**LIVE Finanse:** `lib/features/finance/finance_screen.dart`  
**DEAD wrapper:** `lib/screens/finance/finance_screen.dart` (tylko `export` — **nie ruszamy**)  
**Provider:** `lib/providers/finance_provider.dart` — **READ-ONLY** (poza ALLOWED LIST)

### GO decisions (Kinga)

1. Rozlicz → lista accepted (payer) do pojedynczego settle (bez batch).
2. Statusy UI po nowemu: Do akceptacji / Zaakceptowany / Sporny / Oddane (model bez zmian).
3. `en_overlay.dart` na ALLOWED LIST — tak.
4. Kolory kategorii w `finance_view_math` (nie `brand_tokens`).
5. Nawigacja jak mock (overview / list / detail / export) — bez 3 tabów.
6. Osobny detail view.
7. Multi/empty childIds → bucket „Wszystkie”.
8. C12: nadal bez developera.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** Finanse E — saldo, szybkie akcje, I–III, lista z filtrami, osobny detail; Rozlicz otwiera listę do rozliczenia pojedynczego wydatku.
2. **Ryzyko:** **WYSOKIE** (finanse), zmitigowane: provider nietknięty; math = istniejące saldo.
3. **Co mogłoby się zepsuć:** overflow kwot (FittedBox), nawigacja wstecz, OCR/export wiring.
4. **Zapobieganie:** unit testy math + balance/baseline zielone; goldeny Stage 4.
5. **Pytania:** zamknięte GO — patrz decyzje powyżej.

Backend: Stage 4 **nie** rusza backendu. Railway auto-deploy: nie dotyczy.

---

## 1) Git gate

- `git fetch`: OK  
- Working tree przed zapisem raportu: **czyste**  
- Bieżący workspace: `rebrand/stage-3` (już zmergowany do integration)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `8b1d5ea026c4046751493340ec9b421c8da6eec7` | 2026-11-29 19:24:26 +0100 | Merge pull request #16 …/rebrand/stage-3 |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:

- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

(`main` / `mobile/main` są ancestorami integration — integration **ahead**, nie behind.)

**SYNC nie wymagany.** Gate Turn A: **OK**.

Turn B utworzy **`rebrand/stage-4` from `origin/rebrand/integration`**.

Uwaga: lokalny `rebrand/integration` jest **za** `origin` (jeszcze na Stage 0c) — Turn B musi startować od **`origin/rebrand/integration`**, nie lokalnego stale tipu.

---

## 2) ALLOWED LIST (Turn B)

Tylko te ścieżki wolno tworzyć/zmieniać (po `GO stage 4` + odpowiedziach):

| Path | Action / scope |
|---|---|
| `lib/features/finance/finance_screen.dart` | LIVE shell: overview E (saldo, QA rows, I/II/III), list + filtry, wiring istniejących akcji; **bez** zmian API `FinanceProvider` |
| `lib/features/finance/widgets/expense_card.dart` | Restyle listy / detail-expand; status labels UI; Semantics; zachować Accept / Spór / Oznacz jako rozliczone / walidację |
| `lib/features/finance/widgets/add_expense_sheet.dart` | Restyle sheetu; **wszystkie pola + walidacja + OCR flow bez zmian logiki** |
| `lib/features/finance/widgets/dispute_expense_sheet.dart` | Restyle; reason required jak dziś |
| `lib/features/finance/widgets/summary_card.dart` | Restyle / ewentualne użycie lub zastąpienie w overview E |
| `lib/features/finance/widgets/split_overview_card.dart` | Restyle who-paid bar (parent A/B tokens, radius 0) |
| `lib/features/finance/widgets/category_bar.dart` | Restyle → lista kategoria · % · kwota (dot) |
| `lib/features/finance/widgets/status_count_chip.dart` | Restyle lub tylko jeśli nadal używany |
| `lib/features/finance/widgets/period_chip.dart` | Restyle filtrów / month chips |
| `lib/features/finance/widgets/*.dart` (nowe) | Np. balance block, quick-action rows, section chrome I/II/III, ops row, list row + 4 px stripe, month nav — **tylko** pod `lib/features/finance/widgets/` |
| `lib/features/finance/finance_view_math.dart` | **NOWY** — pure: row effect, who-paid split, per-child totals, category %, round-to-grosze, balance sentence helpers |
| `test/features/finance/finance_view_math_test.dart` | **NOWY** — unity jak w briefie |
| `test/goldens/**` | Goldeny Stage 4 (overview / list / add sheet) + manifest; widths 360/390/430; textScale 1.3/2.0 |
| `test/**` (nowe widget) | Overflow FittedBox; filtry listy; Semantics stanów — **bez** edycji asercji w balance/baseline |
| `integration_test/screenshots_test.dart` | **Tylko jeśli** selektory `Wydatki` / overview się rozjadą po restylu |
| `docs/rebrand/impact-stage-4.md` | Ten raport + raw summaries po Turn B |

**Do potwierdzenia GO (pytania) — opcjonalnie na listę:**

| Path | Dlaczego |
|---|---|
| `lib/l10n/en_overlay.dart` | Nowe stringi PL (`Marek ma Ci oddać`, `Do akceptacji`, `Oddane`, sekcje I–III, …) wymagają EN wg protokołu — **nie ma dziś na brief ALLOWED LIST** |

**Must stay green unchanged (logika):**

- `test/finance_balance_test.dart` — **zero** zmian asercji / setupu
- `test/rebrand_baseline/finance_baseline_test.dart` — **zero** zmian asercji / setupu

**Read-only (używamy, nie edytujemy w 4):**

- `lib/providers/finance_provider.dart` (+ `ParentNetBalance`, `paidTotalsForParents`, `netBalance*`, `signedBalanceForUser`, `updateExpenseStatus`, demo seed)
- `lib/models/finance.dart` / `Expense` / `Expense.statusLabel` / `statusColor` (mapowanie etykiet E **w UI**, nie w modelu — pyt. 2)
- `lib/data/repositories/finance_repository.dart`, serializers, backend
- `lib/theme/brand_tokens.dart`, `lib/theme/brand_text.dart` (używamy tokenów; **nie** edytujemy plików theme — pyt. 4 o kolory kategorii)
- `lib/screens/finance/finance_screen.dart` (DEAD export)
- `lib/features/parent/widgets/finance_snapshot_card.dart` (DEAD na Start — poza listą)
- `lib/widgets/parent_tab_scaffold.dart` — poza listą; akcje headera zmieniamy tylko przez props z `finance_screen`
- Netlify / `web/**` / `main`

**Poza listą = violation**, w szczególności: Start/calendar/messaging, `FinanceProvider`, modele, API, `brand_tokens.dart` (chyba że GO rozszerzy listę).

---

## 3) Symbol inventory (LIVE) + usages

### LIVE vs DEAD

| Path | Status | Usages |
|---|---|---|
| `lib/features/finance/finance_screen.dart` | **LIVE** | `parent_dashboard.dart` (via DEAD export) |
| `lib/screens/finance/finance_screen.dart` | **DEAD WRAPPER** | import z `parent_dashboard.dart` |
| `lib/features/finance/widgets/*` | **LIVE** (tylko z finance_screen) | brak call sites poza finance feature |

### Classes / widgets (do restylu / ewentualnego rozbicia)

| Symbol | File | Usages (lib/ + test/) |
|---|---|---|
| `FinanceScreen` / `FinanceScreenState` | `finance_screen.dart` | `parent_dashboard.dart` (`GlobalKey`, `openExpense`) |
| `openExpense` | `FinanceScreenState` | `parent_dashboard.dart` |
| `_buildBalanceTab` / `_buildExpensesTab` / `_buildReportsTab` | private | tylko finance_screen |
| `_addExpense` / `_exportFinances` / `_showDisputeSheet` | private | finance_screen |
| `ExpenseCard` / `ExpenseCardState` | `expense_card.dart` | finance_screen list |
| `AddExpenseSheet` | `add_expense_sheet.dart` | finance_screen `_addExpense` |
| `DisputeExpenseSheet` | `dispute_expense_sheet.dart` | finance_screen |
| `SummaryCard` | `summary_card.dart` | finance_screen balance tab |
| `SplitOverviewCard` | `split_overview_card.dart` | finance_screen balance tab |
| `CategoryBar` | `category_bar.dart` | finance_screen balance tab |
| `StatusCountChip` | `status_count_chip.dart` | finance_screen balance tab |
| `PeriodChip` | `period_chip.dart` | finance_screen reports tab |
| `_ReportPeriod` / `_FinanceReportType` | private enums | finance_screen reports |

### Provider API (READ-ONLY — call sites w finance UI)

| Symbol | Role | Call sites w finance LIVE |
|---|---|---|
| `paidTotalsForParents` | who-paid / saldo (pełna kwota) | `finance_screen`, `split_overview_card` |
| `netBalanceParentBOwesParentA` / `netBalanceBetweenParents` | saldo | pośrednio / reports |
| `signedBalanceForUser` | signed viewer amount | (dostępny; screen dziś liczy lokalnie z `paidTotals`) |
| `balanceHeadline` | stary headline „X winien Y” | reports tab |
| `_countsTowardPaidBalance` | private: `accepted` \|\| `settled` | tylko provider |
| `expensesInRange` / `categoryTotals` / `categoryTotalsInRange` | filtry / raporty | finance_screen |
| `pendingRefundForUser` / `totalPending` / counts | chipy | finance_screen |
| `updateExpenseStatus` | accept / settle / dispute | finance_screen + sheets |
| `parseReceipt` / `addExpense` | OCR + create | add_expense_sheet |
| `initializeSampleData` demo | baseline | tests + demo |

### Model (READ-ONLY)

| Symbol | Today | Stage 4 display target (UI map) |
|---|---|---|
| `Expense.statusLabel` | `Oczekuje` / `Zaakceptowany` / `Sporny` / `Rozliczony` | UI: `Do akceptacji` / `Zaakceptowany` / `Sporny` / `Oddane` (**bez** zmiany modelu — pyt. 2) |
| `Expense.statusColor` | hard-coded Material | UI tags wg guidelines §8.4 + tokens |
| `Expense.amountDue` | `amount * splitRatio` | share preview; **nie** do salda |
| `Expense.childIds` | `List<String>` (brak klasy `ExpenseChild`) | multi-child — patrz reguła poniżej |
| `Expense.note` | dispute reason / note | pokazać przy Sporny |

### Strings (PL → `context.tr`; EN → pyt. 3)

Nowe / zmienione copy z mock E (niepełna lista):

- `Saldo rozliczeń`
- `Marek ma Ci oddać` / `Masz oddać Markowi` / `Jesteście rozliczeni` (imię dynamiczne)
- `od <data>` note
- `Dodaj` / `Skanuj paragon` / `Rozlicz` / `Eksport PDF`
- `I. Do decyzji` / `II. Wydatki w …` / `III. Ostatnie operacje`
- `po akceptacji` / `nie liczy się do salda` / `rozliczone`
- Status UI: `Do akceptacji` / `Oddane` (vs dziś `Oczekuje` / `Rozliczony`)

Istniejące EN w `en_overlay.dart` dla `Oczekuje`, `Rozliczony`, `Sporny`, `Zaakceptowany` — nowe klucze wymagają dopisania.

### Analytics

W `lib/features/finance/**` **brak** `AnalyticsService.logEvent` na tapach. Stage 4 **nie** dodaje nowych event names.

### Widget keys / routes

- Brak named routes finance; sheety = modal. Nie zmieniamy keys/semantics **labels funkcjonalnych** poza dodaniem Semantics dla stanów wizualnych (brief).
- `FinanceScreen.openExpense` / `openExpenseId` API widgetu — **zachować** (Start → wydatek).

---

## 3b) Balance / view-math — dokumentacja reguł (z KODU)

### Istniejące saldo (NIE ZMIENIAMY)

Z `FinanceProvider`:

1. Do salda wchodzą tylko `ExpenseStatus.accepted` **oraz** `ExpenseStatus.settled`.
2. `pending` i `disputed` **nie** wchodzą (C3 potwierdzone w kodzie).
3. Licznik = **pełne** `Expense.amount` per `paidBy` (nie `amountDue` / `splitRatio`).
4. `net = paidByA − paidByB` (dodatni = B winien A).
5. `signedBalanceForUser`: dodatni = inni winni viewerowi.

**Demo seed baseline (już testowane):** accepted+settled → A 460 / B 180 → net **280**.

### Mock HTML vs app (STOP informacyjny)

`finanse-E.html` liczy saldo ze **share** (`otherOwes`) i tylko status `ok` (bez `paid`).  
**Stage 4 nie przejmuje matematyki mocka.** UI E dostaje liczby z istniejącego salda; `finance_view_math` musi być z nim spójny.

### Row effect (propozycja pure fn)

Dla viewerId:

- jeśli status **nie** wchodzi do salda → `countsTowardBalance = false`; efekt wyświetlany jako „po akceptacji” / „nie liczy się…” / bez wliczania do sumy testowej
- jeśli `accepted|settled` i `paidBy == viewer` → `+amount`
- jeśli `accepted|settled` i `paidBy == other` → `−amount`
- **Suma efektów po accepted+settled == `signedBalanceForUser`** (demo seed + fixtures)

Uwaga brief: „accepted & unsettled”. W kodzie **settled też liczy się do salda**, więc test równości obejmuje **accepted ∪ settled** (nie tylko „nie-rozliczone”). Settled w UI: grey + „rozliczone”, ale nadal w sumie salda — zgodnie z providerem. Zmiana tego = Stage 5e / osobna decyzja, nie Stage 4.

### Multi-child (brak `ExpenseChild`)

W kodzie jest `Expense.childIds: List<String>`:

- `expensesInRange(..., childId: X)`: empty `childIds` → wydatek **wchodzi dla każdego** dziecka; non-empty → tylko gdy `contains(X)`; kwota **pełna** (bez dzielenia na dzieci).
- Test: `finance_balance_test` „report child filter keeps only matching and shared expenses”.

**Reguła Stage 4 (dokumentowana w `finance_view_math` + teście):**  
per-child totals = suma `amount` wydatków miesiąca (statusy jak w who-paid month total — accepted+settled, spójnie z month section), z tą samą regułą include co `expensesInRange`. Suma po dzieciach **może** przekroczyć total miesiąca (shared/empty / multi-id) — to nie jest bug względem istniejącej logiki. Bucket „Oboje/kilka” — **pyt. 7**.

### Grosze

`roundToGrosze(x) = (x * 100).round() / 100` (half-away / Dart `round` na int) — unit testy empty month + rounding.

### Who-paid / category %

- Who-paid month: te same statusy co `paidTotalsForParents` w zakresie miesiąca.
- Category %: `amount / monthTotal` po tych samych wydatków; 0 gdy empty month.

---

## 3c) Istniejące akcje (wiring overview)

| QA row | Istniejące źródło w kodzie |
|---|---|
| Dodaj | `_addExpense(..., ocrMode: false)` → `AddExpenseSheet` |
| Skanuj paragon | `_addExpense(..., ocrMode: true, autoLaunchSource: camera/gallery)` |
| Rozlicz | **Brak batch „Rozlicz wszystkie”.** Dziś tylko per-expense `updateExpenseStatus(..., settled)` gdy payer + `accepted` (`ExpenseCard`). Stage 5e = settle-batch. → **pyt. 1** |
| Eksport PDF | `_exportFinances` / zakładka Raporty |

**I. Do decyzji:** lista pending (other → do Ciebie; own → „czeka…”) **bez** przycisków Accept/Reject na overview (Stage **5a**). Na liście/karcie **nie usuwamy** istniejących Accept/Spór (funkcjonalność zostaje reachable).

---

## 4) Web impact

- Zmiany tylko na `rebrand/stage-4` → PR do `rebrand/integration`.
- **Nic nie trafia na `main`** / Netlify.
- `finance_screen` + widgets są **shared** Flutter: produkcyjny web z `main` **bez** tego UI do czasu osobnego planu; mobile/rebrand fork wizualnie inny.
- OCR: istniejący `kIsWeb` → gallery zamiast camera — **zachować**.
- Pytanie web: czy Kinga chce kiedyś ten sam E na web — **nie robimy w Stage 4**.

---

## 5) Dependent tabs / features

| Area | Impact |
|---|---|
| Start | Pośredni: `openExpense` / tab Finanse musi działać |
| Czat | Brak |
| Kalendarz | Brak |
| Finanse | **TAK** — pełny restyle LIVE |
| Dokumenty / Eksport | Eksport PDF z finance zostaje (istniejący `ExportsProvider`); Stage 5f = osobny checkbox export |
| Dziecko | Brak |
| Ustawienia | Brak |
| Login / registration / recovery | Brak |
| Demo mode & seed | Read-only provider; UI czyta te same liczby (baseline 280) |
| Offline sync | Zachować `pollFinanceNow` / disable jak dziś |
| E2E encryption | Brak |
| Push | Brak |
| English overlay | Nowe stringi → pyt. 3 |
| Analytics | Brak nowych event names |
| Bottom nav | Nie w Stage 4 (C9) |

---

## 6) Risk level

**HIGH** (formalnie: finance / saldo / statusy wydatków / integralność settle path — nawet przy presentation-only).

Mitigacje:

- Provider + balance/baseline testy nietknięte.
- Nowe wyliczenia tylko w `finance_view_math` + unit test równości z `signedBalanceForUser`.
- Nie usuwamy Accept / Spór / settle per-item / OCR / export.
- FittedBox na dużych kwotach + goldeny textScale 2.0 @ 360.

---

## 7) Tests — coverage & gaps

### Już jest

- `test/finance_balance_test.dart` — saldo pełnych kwot, pending ignore, child filter
- `test/rebrand_baseline/finance_baseline_test.dart` — demo counts + 280 net
- Goldeny stage_1b/2/3 — wzorzec variantów
- `integration_test/screenshots_test.dart` — `finance_overview` / `finance_list` / `finance_add_sheet`

### Luki → Stage 4 wypełni

1. `finance_view_math_test.dart`: sum row effects == signed balance (demo + fixtures); multi-child include rule; empty month; grosze.
2. Widget/golden: overview E, list+filters+stripe, add sheet; 360/390/430; ts 1.3/2.0; overflow `12 345,67 zł`.
3. Semantics: pending / disputed / settled announced in words.
4. **Nie** zmieniamy asercji balance/baseline.

### Baseline Turn A (raw)

**`flutter analyze`:**

```
372 issues found. (ran in 3.6s)
```

Breakdown (z loga): **0** `error •`; **267** `warning •`; **105** `info •` (pre-existing; nie naprawiamy w Turn A).

**`flutter test`:**

```
00:11 +288 -2: Some tests failed.
```

Pre-existing failures (nie finance; nie fixujemy w Stage 4):

1. `test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2` — Expected `<2>`, Actual `<null>`
2. `test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner` — Expected `true`, Actual `false`

Finance baseline + balance: **przechodzą** w tym runie.

Backend `npm test`: **NOT RUN** (Stage 4 nie rusza backendu).

---

## 8) Open questions for Kinga (GO)

1. **Rozlicz (QA row):** dziś nie ma batch settle — tylko „Oznacz jako rozliczone” na pojedynczym accepted (payer). W Stage 4: (a) wiersz otwiera listę `accepted` / scroll do pierwszego, (b) pętla istniejących `updateExpenseStatus(settled)` dla accepted gdzie viewer=payer, (c) wiersz widoczny ale snackbar „wkrótce” do 5e, (d) inne?
2. **Status labels:** mapować tylko w UI finance (`Do akceptacji` / `Oddane`) **bez** zmiany `Expense.statusLabel` w modelu (PDF/export zostaje przy starych stringach do osobnego stage)? Zakładam **tak**.
3. **`lib/l10n/en_overlay.dart`:** dodać do ALLOWED LIST? (protokół wymaga EN dla nowych stringów)
4. **Kolory kategorii (§3.4):** mapa hex w `finance_view_math` / widgetach finance (ALLOWED), czy wolno dopisać tokeny do `brand_tokens.dart` (dziś poza listą)?
5. **Zakładki:** zachować 3 taby Saldo / Wydatki / Raporty (Saldo = overview E, Wydatki = list+filtry, Raporty = istniejący export), czy spłaszczyć nawigację jak mock (sum / list / add)?
6. **Detail:** restyl expand w `ExpenseCard` (jak dziś) vs osobny „ekran” detail w stacku finance (nadal w ALLOWED widgets)?
7. **Per-child dots:** empty `childIds` → bucket „Wszystkie dzieci”; multi-id → osobny bucket „Kilka dzieci” **bez** dublowania kwoty w każdym dziecku — OK?
8. **C12:** do końca Stage 4 plan wymaga nazwiska developera albo świadomego „No developer” (już w decisions). Potwierdzasz status C12 na teraz?

---

## 9) Turn B plan (po GO) — skrót

1. Branch `rebrand/stage-4` from `origin/rebrand/integration`; tag `pre-stage-4` przed merge request.
2. `finance_view_math.dart` + unit tests first (saldo equality).
3. Restyle overview → list → sheets; Semantics; FittedBox.
4. Goldeny + analyze/test; screenshots BEFORE/AFTER.
5. PR → `rebrand/integration` (template D); merge dopiero po `MERGE OK`.

WAITING FOR KINGA: GO / NO-GO

---

## Turn B — raw summaries

**`flutter analyze lib/features/finance`:**

```
3 issues found. (ran in 2.0s)
```

(wszystkie `info` • `use_key_in_widget_constructors` na istniejących sheetach/card — 0 error / 0 warning)

**`flutter test`:**

```
00:12 +304 -2: Some tests failed.
```

Pre-existing (nie Stage 4):

1. `test/recovery_code_onboarding_test.dart: registerWorkspace…`
2. `test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner`

Finance: `finance_balance_test`, `finance_baseline_test`, `finance_view_math_test`, Stage 4 goldens — **zielone**.

**Screenshots iOS simulator BEFORE/AFTER:** NOT RUN (brak sesji sim w tym Turn B; goldeny Stage 4 pokrywają overview/list).

**PR:** nie otwarty — czekam na prośbę o commit / push / `gh pr create`.
