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

- Gałąź store / TestFlight: **`mobile/main`**
- Tag punktu wyjścia rebrandu: **`pre-rebrand`** (= commit `104250bb` z `origin/main` w dniu Stage 0a)
