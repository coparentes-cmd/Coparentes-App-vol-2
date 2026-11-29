# Impact report — Stage 0a (Branches, docs and rules)

**Turn:** A + B notes  
**Date:** 29 Nov 2026  
**Verdict Turn B:** executed after Kinga answers + `GO stage 0a`

---

## PODSUMOWANIE DLA KINGI

1. **Co się zmieni dla użytkownika:** nic w aplikacji — dokumenty, reguły Cursor, gałęzie `mobile/main` + `rebrand/integration`.
2. **Ryzyko:** NISKIE (docs/rules); baza mobilna = `origin/main` (`104250bb`) po pustym `diff` vs `feature/f2b-on-f3`.
3. **Co mogło się zepsuć:** przypadkowy web deploy z rebrand — Netlify już tylko `main` (Kinga).
4. **Zapobieganie:** work na `rebrand/stage-0a`; PR tylko do `rebrand/integration`; lokalny `main` nietknięty; untracked w `.git/info/exclude`.
5. **Pytania domknięte / otwarte:**
   1. Untracked zostają, exclude lokalny — DONE.
   2. TestFlight lineage → `mobile/main` z `origin/main` — DONE (diff pusty).
   3. `gh` — DONE.
   4. Apple Developer / ASC — **nie wypełnione w GO** (zostaw placeholder w `release-backend.md`).
   5. Netlify tylko `main` — potwierdzone.
   6. Staging backend — **nie wypełnione w GO**.
   7. Rodzina `test-rebrand-*` — przed 0c.
   8. **`docs/branding-coparentes.md`:** untracked → **NIE** dodano nagłówka DEPRECATED (na życzenie Kingi); plik lokalnie excluded, nie commitowany.

---

## 1. Git state

| Ref | Hash | Date | Note |
|---|---|---|---|
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 | web production |
| `origin/feature/f2b-on-f3` | `391c1ee68857e353200b699f4586d383269c5646` | 2026-11-22 | tree **identical** to `origin/main` (`git diff` empty) |
| `mobile/main` | `104250bb…` | created Stage 0a | TestFlight / store from now |
| `pre-rebrand` tag | `104250bb…` | created Stage 0a | rollback point |
| `rebrand/integration` | `104250bb…` | created Stage 0a | PR target |
| local `main` | `ec295c74…` | untouched | still 26 behind origin; **not updated** |

Tracked dirty at start of Turn B: **none**.

---

## 2b. ALLOWED LIST (actual Turn B)

| Path | Action |
|---|---|
| `docs/rebrand/**` | plan, guidelines (+§14), mockups, assets, prompty, impact, `ci.md`, `release-backend.md` |
| `.cursor/rules/safety.mdc` | created (chat-wide protocol rule) |
| `.cursor/rules/brand.mdc` | created |
| `docs/branding-coparentes.md` | **NOT modified** (untracked; Kinga) |
| `pakiet-cursor/` | deleted after move (was untracked) |
| `.git/info/exclude` | local excludes only (not committed) |

Git ops: `mobile/main`, `pre-rebrand`, `rebrand/integration`, `rebrand/stage-0a`.

---

## 2c–2g

- **Symbols:** none in `lib/` / tests / backend code.
- **Web:** changes only on mobile branches; Netlify production = `main` only.
- **Tabs/features:** none affected.
- **Risk:** LOW (docs) / process MEDIUM mitigated.
- **Tests:** baseline below; no assertion changes.

---

## 3. Baseline (Turn A) + Turn B re-run

### Turn A
```
flutter analyze → 648 issues found. (0 errors / 530 warnings / 118 infos)
flutter test → All tests passed! (+203)
backend npm test → NOT RUN
```

### Turn B (on `rebrand/stage-0a` = base `104250bb` + docs)
```
flutter analyze --no-fatal-infos --no-fatal-warnings
502 issues found. (ran in 4.1s)
```
```
flutter test
+222 -2: Some tests failed.
```
Pre-existing on mobile/main tip (not introduced by 0a docs/rules):
1. `recovery_code_onboarding_test.dart` — tour step Expected 2, Actual null
2. `cookie_consent_controller_test.dart` — first visit banner Expected true, Actual false

Backend npm test: NOT RUN  
Screenshots/goldens: NOT RUN  
PR: https://github.com/coparentes-cmd/Coparentes-App-vol-2/pull/8

---

## Notes

- `DEVELOPMENT_TEAM` missing in Xcode project — noted only, not changed.
- Backend auto-deploy on merge to backend `main` — documented in `release-backend.md` (critical for 5e).
- Protocol rule update (Kinga): protocol applies whole chat; never re-ask; `PROTOCOL MISSING` only for new chat without paste and without this rule file.
