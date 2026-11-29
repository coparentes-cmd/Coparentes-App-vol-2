# CI i Netlify — gałęzie mobilne vs web

Cel: **produkcyjny web zawsze z `main`**. Gałęzie `rebrand/*` i `mobile/*` nigdy nie publikują strony web.

## Stan (Stage 0a, 29 Nov 2026)

- Kinga potwierdziła: Netlify **buduje tylko `main`**, **Deploy Previews wyłączone**.
- `netlify.toml` w repo **nie edytujemy** w tym planie (web nietykalny).
- GitHub Actions (`.github/workflows/flutter-test.yml`) dziś odpala się na `main` / PR do `main` — ochrona PR do `rebrand/integration` dochodzi w Stage 0b.

## Jak ustawić „tylko production branch” (gdyby kiedyś wróciło)

Instrukcja dla Kingi (panel Netlify, bez kodu):

1. Wejdź na [https://app.netlify.com](https://app.netlify.com) i otwórz site Coparentes (np. getcoparentes.app).
2. **Site configuration** (lub Project configuration) → **Build & deploy**.
3. Sekcja **Branches and deploy contexts** (lub **Continuous Deployment → Branches**).
4. **Production branch:** ustaw na `main` (tylko ta gałąź = produkcja).
5. **Branch deploys:** wybierz **None** / **Deploy only the production branch** — nie „All” i nie „Let me add individual branches”.
6. **Deploy Previews:** **Off** (wyłączone) — żeby PR z `rebrand/*` nie dostał podglądu web.
7. Zapisz (**Save**).
8. Sprawdź listę Deploys: po pushu na `rebrand/stage-*` **nie** powinno powstać nowego deployu web.

### Screenshot placeholders

- `[SCREENSHOT: Netlify → Build & deploy → Branches — production = main, branch deploys = none]`
- `[SCREENSHOT: Deploy Previews = Off]`

## Git — reguła kierunku

| Dozwolone | Zabronione |
|---|---|
| `main` → `rebrand/integration` (prompt SYNC) | merge / PR / push `rebrand/*` lub `mobile/*` → `main` |
| PR `rebrand/stage-*` → `rebrand/integration` | bezpośredni push na `rebrand/integration` lub `mobile/main` (od 0b) |
| TestFlight tylko z `mobile/main` | budowanie store z `main` po Stage 0a |

## Mobile release

## Stage 0b — CI i ochrona gałęzi (kliknięcia dla Kingi)

Cel: mobilne PR-y mają automatyczny quality gate, a web `main` nie zostaje zablokowany.

### Co jest w repo po Stage 0b

- `.github/workflows/mobile-ci.yml`:
  - trigger: PR do `rebrand/integration` i `mobile/main`
  - Flutter pinned: `3.47.9`
  - kroki: `flutter pub get` -> `flutter analyze --no-fatal-infos --no-fatal-warnings` -> `flutter test --reporter json`
  - known-failures gate z `test/known_failures.txt`
- `.github/workflows/update-goldens.yml`:
  - trigger: `workflow_dispatch` z inputem `branch`
  - uruchomienie: `gh workflow run update-goldens -f branch=<branch>`
- `test/known_failures.txt`:
  - CI ma failować, gdy padnie test spoza listy lub gdy test z listy przestanie failować.

### Frontend branch protection (kliknięcia)

Repo `coparentes-cmd/Coparentes-App-vol-2`:
1. Settings -> Branches -> Add branch protection rule
2. Reguła `rebrand/integration`:
   - Require a pull request before merging: ON
   - Require status checks to pass before merging: ON (`Mobile CI / test`)
   - Do not allow bypassing the above settings: ON
   - Block force pushes: ON
   - Do not allow deletions: ON
3. Reguła `mobile/main`:
   - Require a pull request before merging: ON
   - Require status checks to pass before merging: ON (`Mobile CI / test`)
   - Do not allow bypassing the above settings: ON
   - Block force pushes: ON
   - Do not allow deletions: ON
4. Reguła `main` (web; bez blokowania hotfixów):
   - Require a pull request before merging: OFF
   - Require approvals: OFF
   - Do not allow bypassing the above settings: ON
   - Block force pushes: ON
   - Do not allow deletions: ON

`main` today (wymagane przed propozycją ochrony): były direct pushe i były merge PR-y; dlatego require-PR/approval na `main` odkładamy.

### Backend Stage 0b

W Stage 0b **nie dodajemy** nowego workflow backendowego.
Automatyczna kontrola backendu pozostaje na istniejącym workflow:
- `.github/workflows/test.yml` (check name: **Backend tests**)
- ten check jest wymagany na backend `main`.

Notatka na później:
- testy na „prawdziwym” Postgresie (wyścigi, migracje) dokładamy w **etapie 5e** w PR tego etapu.

Backend `main` protection:
- Require a pull request before merging: ON
- Require status checks to pass before merging: ON (`Backend tests`)
- Do not allow bypassing the above settings: ON
- Block force pushes: ON
- Do not allow deletions: ON
- dodatkowe wymaganie approvals count: OFF

- Gałąź store / TestFlight: **`mobile/main`**
- Tag punktu wyjścia rebrandu: **`pre-rebrand`** (= commit `104250bb` z `origin/main` w dniu Stage 0a)
