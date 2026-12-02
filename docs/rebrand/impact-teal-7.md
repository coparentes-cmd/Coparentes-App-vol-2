# Impact report — Teal T7 (final sweep, no new design)

**Branch:** `rebrand/teal-7` from `rebrand/integration` @ `0d5093deb41684f937b0b5f26e76fcb73cc5c18d`  
**Date:** 1 Dec 2026  
**Turn:** B (coded; awaiting MERGE OK T7)  
**GO:** (1) small type = lista only; (2) bez screenshotów; (3) `User.roleColor` → tokeny; (4) HTML mockupy = archiwum

---

## PODSUMOWANIE DLA KINGI

1. Cienie tekstu na trawie: F `#14160A` → `BrandTokens.ink` @ 50%. `User.roleColor` → tokeny (jak AppTheme).
2. Ryzyko NISKIE. Bez screenshotów. Small type 10–12 tylko na liście (Czat/Dokumenty/Settings/auth…).
3. Leftovery F/blue: Czat, Dokumenty, cookie, Ustawienia purple — później / 6b / C13.
4. Aliasów F z 0 użyć nie było — nic nie usunięto.
5. Po merge T7: można wrócić do 6b / stages 8–9 (TD1); layout salda osobno.

---

## ALLOWED LIST done

| Path | Action |
|---|---|
| `lib/features/child/child_dashboard.dart` | grass shadows → ink@0.5 |
| `lib/models/user.dart` | `roleColor` → BrandTokens |
| `docs/rebrand/coparentes-brand-guidelines.md` | §12 items 3/7/8 marked done |
| `docs/rebrand/teal-progress.md` | T6 Merged; T7 In PR |
| `docs/rebrand/impact-teal-7.md` | this report |

Goldens stage_7: **passed without regenerate** (shadow within tolerance).

---

## Hex leftovers (not fixed — later)

| Area | Example |
|---|---|
| Ustawienia | `settings_screen.dart` `6A1B9A` |
| Czat | `messaging.dart` `1565C0` + Material colours |
| Dokumenty | purple fills |
| Cookie | emerald / electric / link blue |
| `app_tokens.dart` | legacy chip palette |
| mockups HTML | palette F archive |

---

## Results

### analyze (T7 files)
```
No issues found!
```

### flutter test (subset child + stage_7)
```
All tests passed!
```

### flutter test (full, local 1 Dec 2026 CET)
```
00:20 +406 -4: Some tests failed.
Failing:
  test/goldens/stage_5a_finance_decision_test.dart: overview 430@1.0
  test/goldens/stage_5b_split_selector_test.dart: add sheet 390@2.0
  test/recovery_code_onboarding_test.dart: … (known)
  test/services/cookie_consent_controller_test.dart: … (known)
```
The two finance goldens **also fail on clean `rebrand/integration` without T7 code** (verified via stash). Turn A baseline earlier the same evening was +408 −2. Outside T7 ALLOWED LIST — not regenerated. Expect CI (or UTC date) to match prior Teal PRs; if CI red on those two only, treat as pre-existing flake / date sensitivity, not T7 regression.

Screenshots: **NOT RUN** (GO). Backend: **NOT RUN**.

**WAITING MERGE OK T7**
