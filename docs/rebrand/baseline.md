# Stage 0c — baseline (demo mode)

## Baseline numbers (from code / deterministic fixtures)

### Finanse (demo seed)
Source: `FinanceProvider.initializeSampleData()` + status rules in `FinanceProvider`.

- `acceptedCount`: `2`
- `pendingCount`: `2`
- `disputedCount`: `1`
- `settledCount`: `1`
- `totalPending` (sum `amountDue` for pending): `173.75 PLN`
- Paid totals for saldo (`accepted + settled`, full amount):
  - parent A: `460.00 PLN`
  - parent B: `180.00 PLN`
- Net balance (`parentB owes parentA`): `280.00 PLN`

## Fields requested for baseline snapshot

### Next handover
- Status: `NOT RUN` (wartość zależna od runtime day + slotów kalendarza w aktualnym seed)
- Planned source: `CalendarProvider` + screenshot automation run

### Unread counts
- Status: `NOT RUN` (zależne od stanu wiadomości i viewer role)
- Planned source: `MessagingProvider` + screenshot automation run

## Screenshot set (step 5, `integration_test/screenshots_test.dart`)

Planned named screenshots:
- `start_parent`
- `calendar_month`
- `calendar_week`
- `calendar_day_panel`
- `finance_overview`
- `finance_list`
- `finance_add_sheet`
- `registration_step_1`
- `registration_step_2`
- `registration_step_3`
- `registration_step_4`
- `child_dashboard_today`

Status:
- `NOT RUN` locally in Stage 0c (zgodnie z ustaleniem: baseline artefacts mają być nagrywane przez CI/update-goldens job, nie ręcznie na Macu).

## Stage 0c closure checklist

- [x] `docs/rebrand/inventory.md` utworzone i uzupełnione (LIVE/DEAD, mapy obszarów, ryzyka).
- [x] `test/flutter_test_config.dart` dodany (ładowanie fontów testowych + app fonts).
- [x] `test/rebrand_baseline/finance_baseline_test.dart` dodany (baseline wartości finansów).
- [x] `integration_test/screenshots_test.dart` dodany (nawigacja i nazwy screenshot set).
- [x] `test/goldens/stage_0c_manifest.md` dodany (zestaw ekranów/wariantów do CI).
- [ ] Goldeny wygenerowane przez CI update-goldens (`NOT RUN` lokalnie; do wykonania w CI).
- [ ] Screenshoty iOS BEFORE/AFTER zapisane do `docs/rebrand/screens/stage-0c/` (`NOT RUN`; do wykonania po uruchomieniu skryptu na symulatorze + porównanie).

## Raw verification lines (after Stage 0c edits)

`flutter analyze`
- `502 issues found. (ran in 2.6s)`

`flutter test`
- `00:09 +224 -2: Some tests failed.`

Pre-existing failing tests (nie naprawiane w 0c):
- `test/recovery_code_onboarding_test.dart` — `Expected: <2>`
- `test/services/cookie_consent_controller_test.dart` — `Expected: true`
