# Stage 0c — Impact report (Turn A, analysis only)

## PODSUMOWANIE DLA KINGI
- Dla użytkownika końcowego w tym etapie nie zmienia się zachowanie aplikacji ani wygląd ekranów (to etap inwentaryzacji i baseline).
- Ryzyko: **ŚREDNIE** (dużo pracy na testach/goldenach i mapowaniu LIVE/DEAD, ale bez zmian logiki produkcyjnej).
- Najbardziej może pęknąć stabilność testów i spójność baseline (fonty, screenshot script, flaky testy istniejące już teraz).
- Ograniczamy ryzyko przez: tylko branch stage, brak zmian web (`main` nietykalny), baseline przed i po, ALLOWED LIST.
- Pytania do Kingi:
  1. Potwierdzasz numer etapu i nazwę brancha docelowego: `rebrand/stage-0c`?
  2. Potwierdzasz, że goldeny mają być uruchamiane wyłącznie przez CI (nie lokalnie na Macu)?
  3. Potwierdzasz, że obecne 2 failing testy traktujemy jako pre-existing i nie naprawiamy ich w 0c?

## 1) Git gate (wymaganie safety)
- `git fetch --all --prune` wykonany: OK
- Working tree: czyste (`git status --porcelain` => brak wpisów)
- Ostatnie commity:
  - `rebrand/integration`: `104250bb86e49a5a04636604bb941f2fe6adbad3` (`2026-11-22T15:13:13+01:00`)
  - `mobile/main` (mobile release branch): `104250bb86e49a5a04636604bb941f2fe6adbad3` (`2026-11-22T15:13:13+01:00`)
  - `main`: `ec295c7406afa584811843501f21766b57008f80` (`2026-11-12T09:16:41+01:00`)
- Divergence check:
  - `rebrand/integration..main` => `0` commitów
  - `rebrand/integration..mobile/main` => `0` commitów
- Wniosek gate: można iść dalej (SYNC prompt **nie jest wymagany** na tym kroku).

## 2) ALLOWED LIST dla Stage 0c
Tylko poniższe ścieżki będą modyfikowane/tworzone w Turn B:
- `docs/rebrand/**`
- `test/goldens/**`
- `test/rebrand_baseline/**` (tylko nowe testy)
- `test/flutter_test_config.dart` (nowy plik)
- `integration_test/**` (tylko nowe pliki)

## 3) Planowane artefakty Stage 0c
- `docs/rebrand/inventory.md` (nowy lub uzupełnienie)
- `docs/rebrand/baseline.md` (nowy)
- `test/flutter_test_config.dart` (nowy; ładowanie fontów)
- `test/rebrand_baseline/finance_baseline_test.dart` (nowy)
- `integration_test/screenshots_test.dart` (nowy)
- `test/goldens/**` (nowe baseline goldeny i warianty)
- ewentualnie folder screenshotów referencyjnych w `docs/rebrand/screens/stage-0c/` (jeśli zapisane w Turn B)

## 4) Symbole, które będą zmieniane + usage map
W Stage 0c **nie planuję zmieniać istniejących symboli produkcyjnych** (`lib/**` bez edycji logiki/biznesu/UI runtime).

Nowe symbole (zostaną dopiero dodane w Turn B, więc obecnie nie mają usage):
- funkcje pomocnicze w `test/flutter_test_config.dart` do ładowania fontów testowych
- testy/asercje w `test/rebrand_baseline/finance_baseline_test.dart`
- flow nawigacji i helpery screenshotów w `integration_test/screenshots_test.dart`

Aktualny stan usage:
- `lib/**`: brak istniejących call-site do nowych symboli (bo pliki jeszcze nie istnieją)
- `test/**`: jw.
- `integration_test/**`: jw.
- backend: nie dotyczy (Stage 0c nie zmienia API)

## 5) Web impact
- Potwierdzam: zakres Stage 0c zostaje na branchach `rebrand/stage-*`; nic nie trafia do `main` w tym kroku.
- Brak zmian w `web/**`, `netlify.toml`, `scripts/netlify-build.sh`.
- Jeśli podczas Turn B wyjdzie potrzeba dotknięcia web-only kodu, zatrzymuję się i zgłaszam pytanie (bez zmian).

## 6) Obszary zależne, które mogą się posypać (do weryfikacji w inventory/baseline)
- Start
- Czat
- Kalendarz (month/week/day panel, wizard, approvals)
- Finanse (overview/list/detail/add, statusy i saldo)
- Dokumenty/Eksport
- Dziecko (child login/dashboard)
- Ustawienia (appearance/colour scheme)
- login/registration/onboarding/recovery code
- demo mode + demo seed
- offline sync
- E2E encryption (w tym recovery flow / ThreadKey touchpoints w opisie)
- push notifications
- English overlay
- analytics events

## 7) Risk level
- **ŚREDNIE**
- Uzasadnienie:
  - dużo artefaktów testowych i dokumentacyjnych do spięcia (inventory + golden + screenshot script),
  - brak planowanych zmian runtime w produkcji,
  - istniejące problemy w baseline (`flutter analyze` i `flutter test`) zwiększają ryzyko „szumu” w weryfikacji.

## 8) Baseline test/analyze (surowe linie)
`flutter analyze`:
- `502 issues found. (ran in 2.9s)`

`flutter test`:
- `00:08 +222 -2: Some tests failed.`

Zidentyfikowane pre-existing failing tests:
- `test/recovery_code_onboarding_test.dart` — `registerWorkspace: no client E2E setup, tour starts at step 2` (`Expected: <2>`)
- `test/services/cookie_consent_controller_test.dart` — `first visit shows collapsed banner` (`Expected: true`)

Uwaga: w Turn A nic nie naprawiam; tylko raportuję baseline.

## 9) Coverage plan + gaps do uzupełnienia w Turn B (0c)
Plan pokrycia:
- goldeny ekranów głównych i warianty (390/1.0 oraz 360/2.0)
- test baseline finansów (`balance`, `pending`, per-status totals) na demo seed/fixtures
- screenshot automation przejścia przez kluczowe ekrany (demo mode)

Gaps obecnie:
- brak gotowego `integration_test/screenshots_test.dart` (do dodania)
- brak centralnego `flutter_test_config` z ładowaniem fontów (do dodania)
- brak pełnego `inventory.md` mapującego LIVE/DEAD i wyjątki tokenów (do dodania)

## 10) Backend check (read-only, wymóg Turn A)
- Sprawdzone źródła:
  - `docs/rebrand/release-backend.md`
  - backend `railway.toml`
- Wniosek operacyjny dla Stage 0c:
  - dokument `release-backend.md` mówi wprost: **merge/push do backend `main` = deploy Railway** (traktowane jako fakt roboczy; wymaga potwierdzenia w panelu Railway Connected GitHub/Trigger).
  - Stage 0c nie wymaga zmian backendu ani uruchamiania `npm test`.

