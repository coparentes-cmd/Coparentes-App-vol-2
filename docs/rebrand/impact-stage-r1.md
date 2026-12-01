# Stage R1 — Impact report (Turn A)

**Turn:** B — coding after `GO stage r1` (1 Dec 2026; typo `rl` accepted as r1)  
**Date:** 1 Dec 2026  
**Branch:** `rebrand/stage-r1` from `origin/rebrand/integration` @ `6684f19`  
**Backend:** **brak PR** (app-only; Kinga potwierdziła 1 Dec 2026)  
**REVIEW GATE (C12):** **NIE**  
**Prerequisite:** Stage 8 zmergowany — **OK**

### GO decisions (Kinga, 1 Dec 2026)

1. **Czat — nazwy załączników:** TAK, **tylko** w raporcie łączonym. Single-type export zostaje przy `Załączniki: N`.  
2. **Demo Dokumenty:** lekki seed (3 przykładowe pliki).  
3. **Backend:** TAK, bez backendu.  
4. **PDF delivery (ALLOWED OK 1 Dec):** Raporty → systemowy **share sheet** (nie cichy zapis w sandboxie). Web: dotychczasowy download. Stare Eksporty/Finanse bez zmian.  
   Dopisane do ALLOWED: `pubspec.yaml`/`pubspec.lock`, `lib/utils/share_pdf_file*.dart`.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** w Ustawieniach szósta grupa **Raporty** (tylko rodzic): checkboxy + Od–Do + jeden PDF; na mobile **share sheet** (Zapisz w Plikach / Mail / …), na web download.
2. **Ryzyko:** **ŚREDNIE** — nowy ekran + składanie PDF; **bez** zmian matematyki finansów, API, DB, auth. Backend nie jest potrzebny.
3. **Co mogłoby się zepsuć:** istniejące single-type / 5f finance PDF (regresja bajtów), Settings layout (6. wiersz), dziecko zobaczyłoby Raporty (musi nie).
4. **Zapobieganie:** tylko ADD w `ExportPdfService` (stare funkcje bez zmian + test hash); child gate w UI + nawigacji; parity testy vs providery; stare Eksporty dalej ukryte (`showExportsTab = false`); lekki demo seed dokumentów.
5. **Decyzje Kingi zapisane (§ powyżej).** Do Turn B potrzebne jeszcze: **GO stage r1**.

**Railway / backend:** Stage R1 **nie** rusza backendu. Merge backend `main` = auto-deploy (fakt z `docs/rebrand/release-backend.md`) — **nie dotyczy** tego stage’u.

---

## 1) Git gate

- `git fetch`: OK  
- Working tree: **czyste** (po usunięciu 24 untracked duplikatów iCloud `* 2*`)  
- Current branch at analysis: `rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `6684f19d40c6636d1f93498df7619e85a1e34c40` | 2026-12-01 19:52:14 +0100 | Merge pull request #34 …/rebrand/stage-8 |
| `origin/mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam tip co mobile/main) |

Divergence:
- `rebrand/integration..origin/main` → **0**
- `rebrand/integration..origin/mobile/main` → **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Turn B utworzy **`rebrand/stage-r1`** z `origin/rebrand/integration` po `GO stage r1`.

---

## 2) LIVE confirmation (inventory)

| Path | Status |
|---|---|
| `lib/features/settings/settings_screen.dart` | **LIVE** — 5 grup; Raporty = 6. po „Rodzina” |
| `lib/features/settings/sections/*_settings_section.dart` | **LIVE** — wzór scaffoldu dla Raporty |
| `lib/features/settings/sections/settings_section_scaffold.dart` | **LIVE** — eyebrow `USTAWIENIA · {GROUP}`; opcjonalnie dodać `subtitle` |
| `lib/features/settings/widgets/settings_group_row.dart` | **LIVE** — ten sam wiersz dla Raporty |
| `lib/screens/exports/exports_screen.dart` | **LIVE ale ukryty** (`FeatureFlags.showExportsTab = false`) — **nie usuwać w R1** |
| `lib/services/export_pdf_service.dart` | **LIVE** — `buildPdf`, `FinancePdfOptions.sheetDefaults`, Hanken PDF |
| `lib/providers/exports_provider.dart` | **LIVE** — `createExport` / `saveExportAsPdf` / `saveBytesAsFile` |
| `lib/providers/documents_provider.dart` | **LIVE** — lista `FamilyDocument`; Turn B: dodać lekki `initializeSampleData` (Kinga GO #2) |
| `lib/widgets/mini_calendar_date_sheet.dart` | **LIVE** — używany w `custody_schedule_wizard.dart` |
| Settings entry | tylko parent Start → `SettingsScreen` (`dashboard_home.dart`); child dashboard **bez** Ustawień |
| Backend exports | `POST /api/exports` + `GET …/download` — `requireParentRole` / `requireNonChildRole` |

---

## 3) Data sources (3a–3d) — decyzja z kodu

### 3a) Istniejący flow eksportu

**Job create (front):**  
`ExportsProvider.createExport(type, fromDate, toDate, threadId?)`  
→ `ExportRepository.createExport` → `POST /api/exports` body:

```json
{ "type": "messages|calendar|finances|fullPack", "fromDate": ISO, "toDate": ISO, "threadId": null }
```

**Backend** (`coparentes-backend-main/src/services/exports.js` + `routes/exports.js`):
- Walidacja Zod: typ + `fromDate`/`toDate` (string) — **custom date range per type już działa**.
- Job tworzony od razu ze `status: 'completed'`, payload zaszyfrowany, `manifestHash`.
- Download: `GET /api/exports/:id/download` → `{ …job, payload }`.
- Child: zablokowany (`requireParentRole` na POST; `requireNonChildRole` na list/download).

**`fullPack` zawiera:** wątki wiadomości (przefiltrowane po `sentAt`) + pozycje kalendarza (`listCalendarExportItems`) + wydatki (`listExpensesInRange`). **Bez Dokumentów.**  
PDF `fullPack` w kliencie: kolejność rozdziałów **Wiadomości → Kalendarz → Finanse** (nie ta z briefu R1).

**PDF zapis:** `ExportsProvider.saveExportAsPdf` → `ExportPdfService.buildPdf` → `saveBytesAsFile` (ten sam helper share/save).

**Demo caveat (ważne dla parity):** `ExportPdfService.demoDownloadPayload` to **osobne** fake items (`exp_demo_*`, inne teksty), **nie** równe seedom `CalendarProvider` / `FinanceProvider` / `MessagingProvider`. Testy „raport = zakładki” **nie** mogą polegać na `demoDownloadPayload` jako źródle prawdy vs taby.

### 3b) Dokumenty

- Model: `FamilyDocument` (`id`, `title`, `category`, `childId`/`childName`, `fileName`, `uploadedById`, `createdAt`, …).
- Lista: `DocumentsProvider.documents` (API `/documents` + cache).
- Filtr raportu: `createdAt` w `[od 00:00, do 23:59:59]` (inclusive); plików **nie** dołączamy — tylko wiersze listy.
- „Wspólne”: brak `childId` / brak `childName` → etykieta „Wspólne”.
- „Kto dodał”: resolve `uploadedById` → imię z `workspace.members` (jak UI dokumentów, jeśli już tak robi; inaczej id/„—”).
- **Demo (Kinga GO #2):** dodać lekki `initializeSampleData` na `DocumentsProvider` + wywołanie z `main.dart` obok innych seedów po `clear()`.

### 3c) Combine w aplikacji

**Tak — app-only.** Nowa pure funkcja np. `ExportPdfService.buildCombinedReportPdf(...)`:
- okładka: nazwa rodziny, okres, generated-at, lista rozdziałów;
- rozdziały **tylko** zaznaczone, stała kolejność: Kalendarz → Finanse → Czat → Dokumenty;
- Finanse = istniejące `_buildFinanceSectionsFiltered` + `FinancePdfOptions.sheetDefaults` (wszystkie dzieci, bez zdjęć paragonów — jak default 5f);
- pusty rozdział: nadal drukowany z „Brak danych w wybranym okresie.”;
- istniejące `buildPdf` / single-type / 5f ścieżki **bez zmian zachowania** (regresja hash/bajtów w testach).

### 3d) Backend?

**STOP nie jest potrzebny.** Brak wymogu nowego endpointu / kolumny / flagi.  
Dokumenty i tak są w kliencie; pozostałe typy mają date range.  
**Backend PR: nie planujemy.**

### Rekomendowana ścieżka danych (Turn B)

| Źródło | Ścieżka |
|---|---|
| Kalendarz / Finanse / Czat (live API) | Opcjonalnie `createExport`+download (ten sam kontrakt co dziś) **albo** dane już załadowane w providerach — wynik filtrowany tym samym okresem |
| Kalendarz / Finanse / Czat (demo + testy parity) | Pure collectory z `CalendarProvider` / `FinanceProvider` / `MessagingProvider` (seed tabów) |
| Dokumenty | Zawsze `DocumentsProvider` + filtr `createdAt` |
| PDF | Tylko nowe combined builder + istniejące buildery sekcji; zapis przez `saveBytesAsFile` |

To spełnia brief „reuse export gdzie działa” **oraz** test „raport = zakładki”.

---

## 4) ALLOWED LIST (Turn B)

| Path | Scope |
|---|---|
| `lib/features/settings/settings_screen.dart` | Wiersz „Raporty” po „Rodzina”; ukryty gdy `user.role == UserRole.child`; divider/summary |
| `lib/features/settings/sections/reports_settings_section.dart` (**new**) | Ekran Raporty (scaffold, checkboxy, Od/Do, CTA, progress, child refuse) |
| `lib/features/settings/sections/settings_section_scaffold.dart` | Opcjonalnie `subtitle:` → `SettingsOliveHeader` (wstecznie kompatybilne) |
| `lib/features/settings/widgets/**` (**new** tylko) | np. `settings_checkbox_row.dart` (≥44 px, brand tokens) — bez zmiany logiki istniejących sheetów |
| `lib/services/export_pdf_service.dart` | **ADD only:** combined-report API + mapowanie dokumentów/załączników nazw; istniejące publiczne zachowania bez zmian |
| `lib/providers/report_provider.dart` (**new**) | Stan checkboxów, od/do (default bieżący miesiąc), `generateAndShare`, progress per chapter, błędy |
| `lib/utils/share_pdf_file.dart` (+ `_io` / `_web` / `_stub`) (**new**, ALLOWED OK) | Share sheet (mobile) / download (web) dla Raporty |
| `pubspec.yaml` / `pubspec.lock` | `share_plus` (ALLOWED OK) |
| `lib/providers/documents_provider.dart` | **Tylko** lekki `initializeSampleData` (demo seed dokumentów — Kinga GO #2); bez zmian upload/API |
| `lib/main.dart` | Rejestracja `ReportProvider` + wywołanie `documentsProvider.initializeSampleData()` w bloku demo seed (obok calendar/finance/messaging) |
| `lib/widgets/mini_calendar_date_sheet.dart` | **Tylko jeśli** okaże się konieczny drobny, wstecznie kompatybilny parametr — domyślnie **nie ruszamy** (Od/Do = dwa single-day picki jak w wizardzie z `requireCompleteRange: false`) |
| `lib/l10n/en_overlay.dart` | Nowe stringi PL→EN |
| `test/export_pdf_service_test.dart` | Regresja single-type/5f hash; combined chapters/order/empty/diacritics |
| `test/stage_r1_*` / `test/goldens/stage_r1/**` (**new**) | Parity data, child gate, goldeny 360/390/430 + ts 1.3/2.0 |
| `docs/rebrand/impact-stage-r1.md` | Ten raport (+ update po Turn B) |
| `docs/rebrand/screens/stage-r1/**` | BEFORE/AFTER screenshoty |
| `integration_test/screenshots_test.dart` | Dojście do Ustawienia → Raporty (demo parent) |

**Poza listą = violation.**  
**Nie ruszamy:** finance maths/models/providers (poza odczytem listy), Finance tab UI, calendar/custody logic, messaging logic, documents upload, auth, consents, backend, `web/**`, `netlify.toml`, `FeatureFlags.showExportsTab` (zostaje `false`).

---

## 5) Symbole / usages (LIVE)

| Symbol | Usages / plan |
|---|---|
| `SettingsScreen` / `SettingsGroupRow` | Main settings; +1 wiersz Raporty |
| `SettingsSectionScaffold` / `SettingsOliveHeader` | Wszystkie grupy 6b; Raporty + opcjonalny subtitle |
| `showMiniCalendarSheet` | `custody_schedule_wizard.dart`; Raporty Od/Do (reuse) |
| `ExportsProvider.createExport` / `downloadExport` / `saveExportAsPdf` | exports_screen, finance_screen, thread_screen; ReportProvider może wołać create/download |
| `ExportPdfService.buildPdf` | saveExportAsPdf + testy — **bez zmian kontraktu** |
| `ExportPdfService.buildCombinedReportPdf` (**new**) | tylko ReportProvider + testy R1 |
| `FinancePdfOptions.sheetDefaults` | 5f sheet + rozdział Finanse w R1 |
| `DocumentsProvider.documents` / `FamilyDocument` | documents_screen; filtr w ReportProvider |
| `FeatureFlags.showExportsTab` | parent_dashboard — **bez zmiany** (`false`) |
| `UserRole.child` | ukrycie wiersza + refuse ekranu Raporty |
| `saveBytesAsFile` | istniejący zapis PDF (web path w `share_pdf_file_web`; stare Eksporty bez zmian) |
| `sharePdfFile` / `SharePdfOutcome` | tylko Raporty (`ReportProvider.generateAndShare`) |
| Stringi `context.tr(...)` | nowe + `en_overlay.dart` |

**Nie zmieniamy:** widget keys istniejących 5 grup (nowy key np. `settings_group_reports`); analytics event names (brak w briefie); `exportTypeToApi` / backend shape.

---

## 6) Web impact

- Praca tylko na `rebrand/stage-r1` → PR do `rebrand/integration`.  
- **Nic nie idzie na `main` / Netlify** w tym stage.  
- Shared Flutter: gdy kiedyś rebrand → main (poza zakresem R1), Settings + PDF pojawią się też na web — **OK produktowo** (Raporty to Settings, nie paywall).  
- `web/**` / `netlify.toml` / build scripts: **nie ruszamy**.

---

## 7) Dependent tabs / features

| Area | Impact |
|---|---|
| Start | Wejście w Ustawienia bez zmian; nowy wiersz w Settings |
| Czat | Tylko odczyt wiadomości do rozdziału; logika wątków bez zmian |
| Kalendarz | Odczyt eventów/custody do rozdziału; wizard/picker reuse |
| Finanse | Bez zmian UI/math; PDF sekcje = 5f defaults |
| Dokumenty/Eksport | Dokumenty: lista do rozdziału; stary tab Eksporty nadal ukryty |
| Dziecko | Brak Ustawień w child UI; dodatkowy refuse Raporty |
| Ustawienia | +1 grupa; reszta 6b bez regresji |
| Login/onboarding/recovery | Brak |
| Demo seed | Kalendarz/finanse/czat + lekki seed dokumentów (GO #2) |
| Offline / E2E / push / EN overlay / analytics | Overlay tak; reszta bez zmian kontraktu |

---

## 8) Risk

**MEDIUM (ŚREDNIE).**

- Nie HIGH: nie ruszamy modeli finansów, hash statusów, API, DB, auth, encryption, consents, payments.  
- MEDIUM bo: nowy flow PDF + parity danych + role gate + Settings chrome.

---

## 9) Pytania dla Kingi — ODPOWIEDZI (1 Dec 2026)

1. **Czat — nazwy załączników:** **TAK**, tylko w raporcie łączonym. Single-type bez zmian (`Załączniki: N`).  
2. **Demo Dokumenty:** **lekki seed** (kilka przykładowych plików). `documents_provider.dart` + demo seed w `main.dart` dopisane do ALLOWED.  
3. **Backend:** **TAK, bez backendu** — potwierdzone.

---

## 10) Stare „Eksporty” — co zostaje / co później

**R1:** `FeatureFlags.showExportsTab = false` bez zmian; kod `ExportsScreen` zostaje.

**Kandydaci do usunięcia w późniejszym stage (nie R1):**
- Tab / rail wiring w `parent_dashboard.dart` pod flagą  
- UI `ExportsScreen` (karty typów, historia, `_ExportConfigSheet`)  
- Ewentualnie uproszczenie `ExportType.fullPack` w UI (backend/PDF mogą zostać dla kompatybilności)  
- **Zostawić na stałe:** `ExportPdfService`, `ExportsProvider`, szybki eksport z Finanse, eksport wątku z Czatu, flagę jako kill-switch

---

## 11) Tests plan (Turn B) + luki baseline

### Wymagane (brief)

- **Data parity:** demo/test fixtures, stały okres → te same liczby/id co providery (eventy/custody, finance totals/balance vs Stage 0c baseline przy okresie obejmującym seed, message ids, document ids) + boundary (pierwszy/ostatni dzień włącznie).  
- **Child:** brak wiersza Raporty; route/section refuse.  
- **Combined PDF:** tylko zaznaczone rozdziały, kolejność stała, Hanken/diacritics, empty sentence.  
- **Regression:** istniejące `buildPdf` single-type + 5f finance → ten sam hash/bajty co przed R1.  
- **Goldeny** Raporty @ 360/390/430 + textScale 1.3/2.0.

### Istniejące pokrycie

- `test/export_pdf_service_test.dart` — 5f / diacritics / toggles  
- `test/rebrand_baseline/finance_baseline_test.dart` — Stage 0c totals  
- `test/goldens/stage_6b_settings_test.dart` — Settings chrome  
- `test/known_failures.txt` — 2 znane failury

### Luki do wypełnienia w R1

- Brak testów combined report / Raporty UI / child gate / parity collectorów — **nowe pliki testów**.

---

## 12) Baseline (Turn A) + after coding (Turn B)

### Turn A baseline

```
248 issues found. (ran in 4.0s)
00:18 +446 -2: Some tests failed.  (known_failures only)
```

### Turn B after coding

```
flutter analyze: 258 issues found. (ran in 4.1s) — 0 error •; +infos from new files / imports
flutter test: 00:21 +461 -2: Some tests failed.

Failing tests:
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```

Pre-existing = `test/known_failures.txt` only. **R1 tests green.**

### Backend `npm test`

**NOT RUN** — backend poza zakresem R1.

### Screenshots iOS

**NOT RUN** — brak drivera sim w tej sesji. README: `docs/rebrand/screens/stage-r1/README.md`.  
`integration_test/screenshots_test.dart` extended to open Raporty.

### Changed / added assertions (PR list)

- `test/settings_screen_smoke_test.dart` — expect Raporty row; scroll to delete account  
- `test/export_pdf_service_test.dart` — R1 regression + attachment-count path  
- `test/stage_r1_report_test.dart` — **new** (parity, child gate, combined PDF)  
- `test/goldens/stage_r1_reports_test.dart` + `test/goldens/stage_r1/*.png` — **new**  
- `test/goldens/stage_6b/main_*.png` — refreshed (Settings hub + Raporty row; screen on ALLOWED LIST)

---

## 13) SIMULATOR CHECK (do PR — 5 kroków)

1. Zaloguj się jako **test parent** (`test-rebrand-*`).  
2. Ustawienia → **Raporty**.  
3. Zaznacz Kalendarz + Finanse + Dokumenty; okres = poprzedni miesiąc.  
4. Pobierz raport → otwórz PDF → porównaj 2–3 liczby/wpisy z zakładkami.  
5. Zaloguj się jako **test child** → **brak** Raporty (wiersz / nawigacja).

---

## 14) Open questions / notes for Turn B

- Eyebrow: scaffold dziś robi `'USTAWIENIA · ${groupName.toUpperCase()}'` (bez `tr` na eyebrow) — spójne z innymi grupami; title przez `context.tr('Raporty')`.  
- Domyślny okres: 1. dzień bieżącego miesiąca → ostatni dzień bieżącego miesiąca; „Do” ≥ „Od”.  
- Progress UI: tekst per chapter podczas generowania; CTA disabled.  
- Tag rollback: `pre-stage-r1` na head `rebrand/integration` przed prośbą o merge.

---

WAITING FOR KINGA: GO / NO-GO
`)
