# Impact report — Stage 0b (CI and branch protection)

**Turn:** A only (no code / no workflows yet)  
**Date:** 29 Nov 2026  
**Branch at analysis:** local `rebrand/stage-0a` (tree identical to `origin/rebrand/integration`)

---

## PODSUMOWANIE DLA KINGI

1. **Co się zmieni dla użytkownika:** nic w aplikacji — tylko CI (GitHub Actions) i instrukcja ochrony gałęzi w `docs/rebrand/ci.md`.
2. **Ryzyko:** NISKIE dla appki; procesowe ŚREDNIE (zła ochrona `main` może utrudnić hotfix web — dlatego `main` tylko po Twoim „tak”).
3. **Co mogłoby się zepsuć:** przypadkowe zablokowanie hotfixów web; podwójne CI w backendzie; złe pinowanie Fluttera → czerwone goldeny później.
4. **Zapobieganie:** nie edytujemy istniejącego `flutter-test.yml` (web); nowy `mobile-ci.yml` tylko na PR do `rebrand/integration` + `mobile/main`; ochrona `main` = opcjonalna po Twojej decyzji; backend ochrona dopiero po merge PR z CI.
5. **Pytania do Kingi (ponumerowane):**
   1. **Flutter pin:** w repo **nie ma** `.fvm` / pinu w README. Lokalnie jest **3.47.9** (stable). Istniejący web CI bierze `channel: stable` bez pinu. **Czy pinujemy mobile-ci na `3.47.9`?**
   2. **Ochrona `main` (web):** dziś idą **i PR-e, i historyczne direct pushe** (patrz § „main today”). Propozycja: na start tylko **no force-push + no deletion**; **require PR / 1 approval dopiero jeśli potwierdzisz**, że hotfix web nadal da się scalić (jedno konto GitHub nie zatwierdzi własnego PR). **Czy zostawiamy `main` bez require-PR na razie?**
   3. **`update-goldens`:** ALLOWED LIST ma tylko `mobile-ci.yml`, a komenda z planu to `gh workflow run update-goldens …`. **Czy wolno dodać drugi plik** `.github/workflows/update-goldens.yml` do ALLOWED LIST?
   4. **`gh` auth:** token konta `coparentes-cmd` jest nieważny (`gh auth status` → Forbidden). Bez odświeżenia nie otworzę draft PR / nie odpalę workflow. **Odśwież `gh auth refresh` przed GO / Turn B.**
   5. **Backend CI:** istnieje już `.github/workflows/test.yml` (bez Postgres service — wiele testów DB się **skipuje**). Stage 0b dodaje **nowy** `backend-ci.yml` z Postgresem. Starego nie ruszamy → na PR do `main` mogą iść **dwa** joby. OK?
   6. **Railway:** według `docs/rebrand/release-backend.md` + skryptów backendu: **merge/push do backend `main` = auto-deploy na Railway**. Potwierdź w panelu Railway, że watch branch = `main` (jeśli jeszcze nie).

---

## 1. Git state (po `git fetch`)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `1f4f1bbcc682535ccebce27c11571e1183e7b656` | 2026-11-29 13:21:21 +0100 | Merge pull request #8 from …/rebrand/stage-0a |
| `origin/mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 from …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |
| backend `origin/main` | `84b9b24d517ef56d9fcb94ca319b557889d1a24c` | 2026-11-22 15:13:10 +0100 | Merge pull request #2 from …/feature/f2b-on-f3 |

**Working tree at fetch:** clean (no porcelain).  
**SYNC:** `origin/main`‥`rebrand/integration` = **0** commits; `mobile/main`‥`rebrand/integration` = **0** commits. SYNC **nie** wymagany.  
**Trees:** local `rebrand/stage-0a` tip `ab6e93eb…` — `git diff` vs `origin/rebrand/integration` empty.

**Branch protection via API:** NOT READABLE (`gh` token Forbidden). Cursor **nie** zmienia settings — tylko dokumentuje kliknięcia dla Kingi.

---

## 2. `main` today — kto i jak pushuje (wymagane przed propozycją ochrony)

**Autorzy (shortlog `origin/main`):** głównie `Kinga Staszewska` (~225), potem `coparentes-cmd` (merge PR-ów).

**First-parent (jak tip `main` się przesuwał):**
- **Od ~21–22 Nov 2026:** tip idzie przez **Merge pull request #3…#7** (konto `coparentes-cmd`) — hotfixy web (#5 compose-nav, #6 tabs-settings) i feature PR-e.
- **Wcześniej (październik – 12 Nov):** długi ciąg **bezpośrednich commitów** na first-parent od `Kinga Staszewska` (bez GitHub PR merge) — typowy workflow „push na `main`”.

**Wniosek:** ścieżka hotfix web **ostatnio** = branch → PR → merge; historycznie = direct push. Wymaganie „1 approval” przy jednym koncie admina **zablokuje** samodzielny hotfix. Dlatego ochrona `main` w Turn B: **najpierw tylko no force-push / no deletion**; require PR + approval **tylko po wyraźnym TAK Kingi** (pytanie 2).

---

## 2b. ALLOWED LIST (Turn B)

### Frontend repo (`Coparentes-App-vol-2`)

| Path | Action |
|---|---|
| `.github/workflows/mobile-ci.yml` | **new** — PR → `rebrand/integration` + `mobile/main`; jobs: pub get, analyze, test; (goldens gdy 0c); **nie** trigger na `main` |
| `.github/workflows/update-goldens.yml` | **new only if Kinga answers YES to Q3** — `workflow_dispatch` + commit na stage branch |
| `docs/rebrand/ci.md` | update — dokładne kliknięcia branch protection (integration, mobile/main, main*, backend main*) |
| `docs/rebrand/impact-stage-0b.md` | this report (+ Turn B notes) |
| other `docs/rebrand/**` | only if needed for CI proof / trivial draft-PR docs touch |

\* `main` settings = conditional on Kinga Q2.  
\*\* backend `main` protection = **after** backend-ci PR is merged (Kinga clicks).

**Explicitly NOT touched:** `netlify.toml`, `web/**`, `scripts/netlify-build.sh`, `.github/workflows/flutter-test.yml` (existing web pipeline), any `lib/**` / app code.

### Backend repo (`coparentes-backend`) — **osobny PR**

| Path | Action |
|---|---|
| `.github/workflows/backend-ci.yml` | **new** — `npm ci` + `npm test` + **Postgres service container**; never remote DB |
| (optional docs in backend) | none unless needed; frontend `docs/rebrand/ci.md` covers click-path |

**NOT edited:** existing `.github/workflows/test.yml` (leave running; Q5).

---

## 2c. Symbols / usages

**Brak zmian symboli w `lib/`, `test/`, `integration_test/`, backend `src/`.**  
Stage 0b = workflow YAML + docs only. `inventory.md` — brak w repo (N/A).

---

## 2d. Web impact

- Nowy mobile CI **nie** odpala się na `main` → istniejący `flutter-test.yml` (analyze + test + **build web**) zostaje.
- Żaden merge `rebrand/*` / `mobile/*` → `main`.
- Ochrona `main` nie jest włączana automatycznie przez Cursor; Kinga klika dopiero po decyzji (Q2).
- Backend: sam plik workflow nie zmienia API; **merge backend PR na `main` = deploy Railway** — dlatego 0b backend PR = tylko CI YAML (bez logiki API).

---

## 2e. Dependent tabs / features

| Area | Impact |
|---|---|
| Start, Czat, Kalendarz, Finanse, Dokumenty, Dziecko, Ustawienia | none |
| login / registration / onboarding / recovery | none |
| demo mode & seed | none |
| offline sync / E2E / push / EN overlay / analytics | none |
| Netlify web production | unchanged (CI file for mobile branches only) |

---

## 2f. Risk

**LOW** for product/runtime.  
**MEDIUM process** if `main` gets require-PR+approval without a second approver account.  
Not HIGH (no models, API, auth, encryption, DB schema).

---

## 2g. Tests covering these areas; gaps Turn B fills

- **Today:** local `flutter test` / existing web Actions on `main`.
- **Gap:** no CI on PRs into `rebrand/integration` or `mobile/main` → Stage 0b adds `mobile-ci.yml`.
- **Gap:** backend Actions bez Postgres service → DB suites skip → `backend-ci.yml` + service container.
- **Gap:** brak `update-goldens` dispatch → job/workflow (Q3).
- **Goldens / screenshots 0c:** jeszcze nie istnieją — mobile-ci uruchomi `flutter test` (goldens dołączą gdy 0c je doda); nie update-ujemy goldenów lokalnie.
- **Prove:** draft PR z trywialną zmianą docs → green check (wymaga działającego `gh`).

**Assertion changes:** none planned.

---

## 3. Baseline (Turn A)

### Frontend

```
flutter analyze --no-fatal-infos --no-fatal-warnings
502 issues found. (ran in 3.1s)
```

```
flutter test
+222 -2: Some tests failed.
```

Pre-existing failures (same as Stage 0a Turn B; **nie** naprawiamy w 0b):
1. `test/recovery_code_onboarding_test.dart` — registerWorkspace: no client E2E setup, tour starts at step 2
2. `test/services/cookie_consent_controller_test.dart` — first visit shows collapsed banner

### Backend

```
backend npm test → NOT RUN (Turn A)
```

Powód: Stage 0b nie zmienia kodu API; lokalny run wymaga Postgres (nigdy remote/Railway). Po GO w PR backend-ci CI samo odpali `npm test` na service-container. Host `DATABASE_URL` nie był odczytywany z `.env` (zakaz sekretów).

### Flutter version discovery

| Source | Result |
|---|---|
| `.fvm` / `.fvmrc` | **absent** |
| `pubspec.yaml` | SDK `>=3.0.0 <4.0.0` only |
| README pin | **none found** |
| Local `flutter.version.json` | **3.47.9** stable (`frameworkRevision` c197ca51…) |
| Existing `flutter-test.yml` | `channel: stable`, **unpinned** |

→ **Pytanie 1 do Kingi (wymagane przed Turn B).**

### Railway auto-deploy (read-only)

Z `docs/rebrand/release-backend.md` + `scripts/push-to-github.sh` / `push-both-repos.sh`: **tak — merge/push backend `main` = deploy.** W polish summary: scalenie PR backendu **jest** wdrożeniem.

---

## 4. Plan Turn B (po `GO stage 0b` + odpowiedzi na pytania)

1. Utworzyć `rebrand/stage-0b` z `origin/rebrand/integration`.
2. Dodać `mobile-ci.yml` (pin Flutter wg odpowiedzi Q1; analyze flags jak web CI: `--no-fatal-infos --no-fatal-warnings` żeby 502 issues nie czerwieniły PR).
3. Zaktualizować `docs/rebrand/ci.md` — dokładne kroki GitHub Settings dla:
   - `rebrand/integration` — require PR, require CI check, no direct push, no force-push, **Do not allow bypassing**
   - `mobile/main` — to samo
   - `main` — wg Q2
   - backend `main` — **dopiero po** merge `backend-ci` PR; require CI, **bez** required approval count (AI REVIEW GATE = review)
4. Osobny PR w backendzie: `backend-ci.yml` (Postgres service, `npm ci`, migrate/generate, `npm test`).
5. Tag `pre-stage-0b` na `rebrand/integration` przed prośbą o merge.
6. Draft PR frontend z trywialnym docs → pokazać green check + link.
7. Nie merge bez `MERGE OK`.

**Screenshots / goldens update:** NOT RUN in 0b (no screen changes; 0c not done).

---

## Open questions (also in PODSUMOWANIE)

See questions 1–6 above.

---

## Turn B update (GO stage 0b)

Decyzje Kingi zastosowane:
1. Flutter pinned `3.47.9` w mobile CI.
2. `main`: tylko `no force-push` + `no deletion` (w `ci.md`), bez require-PR i bez approvals.
3. Dodany workflow `update-goldens.yml` i dodany do ALLOWED LIST.
4. `gh auth` odświeżone przez Kingę.
5. Backend `test.yml` zostaje bez zmian i jest workflowem referencyjnym dla backend `main` w Stage 0b (check `Backend tests`).
6. Dwa znane failing testy zostały wpisane do `test/known_failures.txt` i są bramkowane przez parser JSON reportera.
7. `flutter analyze` w CI pozostaje w trybie errors-only (`--no-fatal-infos --no-fatal-warnings`).

### ALLOWED LIST (final for Stage 0b)

- `.github/workflows/mobile-ci.yml` (new)
- `.github/workflows/update-goldens.yml` (new)
- `test/known_failures.txt` (new)
- `docs/rebrand/**`
- backend repo: brak nowych plików workflow w finalnym Stage 0b (PR z `backend-ci.yml` został zamknięty bez merge)

### Local verification after changes

```
flutter analyze --no-fatal-infos --no-fatal-warnings
502 issues found. (ran in 2.9s)
```

```
flutter test
+222 -2: Some tests failed.
```

Failing tests (exactly expected):
- `test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2`
- `test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner`

### Backend correction after PR review

- PR backend z `.github/workflows/backend-ci.yml` został **zamknięty bez merge**.
- Powód: wyjątek merge dotyczył tylko starego `test.yml`; weryfikacja runów wykazała, że `Backend tests` na bazowym commicie backend `main` (`84b9b24d`) był **zielony**, więc nie był to fail pre-existing.
- Finalna decyzja Stage 0b: backend zostaje na istniejącym checku `Backend tests`; rozszerzenie o testy postgres/race/migration przeniesione do etapu 5e.
