# Impact report — Teal T5 (calendar / finance colours + status tags + DATA)

**Branch:** `rebrand/teal-5` from `rebrand/integration` @ `e9d41306`  
**Date:** 30 Nov 2026  
**Turn:** B (coded; awaiting MERGE OK T5)  
**Source:** brand book v2.0 §8.4–§8.7; TD2 / TD3 / TD6 zatwierdzone; GO T5 answers

---

## PODSUMOWANIE DLA KINGI

1. **Co się zmieniło:** kolory wydarzeń/zamian/statusów wydatków, kropki DATA (+ ring Jedzenie / hollow Inne), ramki kalendarza na `line`, dziś 2 px brand, pola 1 px brand, kwota salda `hero` 34.
2. **Ryzyko:** ŚREDNIE (tylko prezentacja; enumy/API bez zmian).
3. **GO:** handover→brand; inne typy→muted; counterProposed/Sporny→warn jak pending; Transport→cykl user; layout salda (zdanie) później po T7.
4. **TD6:** jedna formuła — **zatwierdzone**.
5. Goldeny stage_3/4/5a zaktualizowane; unit `teal_t5_colours_test`.

---

## ALLOWED LIST (Turn B)

| Path | Action |
|---|---|
| `lib/models/calendar.dart` | typeColor / statusColor → tokens |
| `lib/models/finance.dart` | statusColor → tokens |
| `lib/features/finance/finance_view_math.dart` | DATA category/child dots |
| `lib/features/finance/widgets/data_dot.dart` | **New** food ring / hollow other |
| `lib/features/finance/widgets/finance_status_tag.dart` | §8.4 + Sporny=pending |
| `lib/features/finance/finance_screen.dart` | DataDot + hero amount |
| `lib/features/finance/widgets/finance_expense_row.dart` | stripe for other |
| `lib/features/finance/widgets/category_bar.dart` | bar colour for other |
| `lib/features/calendar/widgets/*` | borders line; legend B ring |
| `lib/widgets/google_style_month_calendar.dart` | today/selection brand; grid line |
| `lib/theme/app_theme.dart` | input 1 px / focus 2 px brand |
| `docs/rebrand/coparentes-brand-guidelines.md` | TD6 wording |
| tests + goldens stage_3/4/5a | |

---

## Turn B results

### analyze (T5 lib files)
```
No issues found!
```

### flutter test
```
00:19 +406 -3: Some tests failed.
Failing: recovery_code_onboarding; cookie_consent_controller; (fixed) app_theme_stage_1b assertion → brand borders
```
After assertion fix: expect +406 −2 (pre-existing only).

Screenshots: NOT RUN. Backend: NOT RUN.

**WAITING MERGE OK T5**
