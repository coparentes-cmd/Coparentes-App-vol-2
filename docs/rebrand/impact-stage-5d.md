# Stage 5d — Impact report (Receipt from photo or PDF: VERIFY first)

**Turn:** B complete (awaiting push / PR / MERGE OK)  
**Date:** 29 Nov 2026  
**Branch:** `rebrand/stage-5d` from `rebrand/integration` (`d567663…`)  
**Rollback tag:** `pre-stage-5d` → `d567663…`  
**LIVE Finanse OCR:** `lib/features/finance/widgets/add_expense_sheet.dart` (+ picker/repo bez zmian logiki)  
**DEAD:** `lib/screens/finance/finance_screen.dart` (export only — nie ruszamy)  
**Backend:** brak PR (App only)  
**Gate C5:** PDF → **opcja A** (backlog); Turn B = presentation photo-only.

### GO decisions (Kinga, 29 Nov ~22:23)

1. **Opcja A** — PDF OCR odłożony (backlog).  
2. Prefill **bez zmian** (kwota + tytuł + kategoria + data); tylko wygląd; **bez** `kIsWeb`.  
3. Smoke OCR Railway (`test-rebrand-*`) — Kinga sama; wynik wklei później.  
4. Copy: odczyt **kwoty, sklepu i daty** (jak dotychczas).

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** „Skanuj paragon” ma drop-zone (aparat + galeria, **bez PDF**); po OCR miniatura + „sprawdź pola”; etykieta kwoty „odczytana, do sprawdzenia”. Prefill jak dawniej.
2. **Ryzyko:** **NISKIE** — presentation only.
3. **Co mogłoby się zepsuć:** layout drop-zone / golden OCR / EN overlay.
4. **Zapobieganie:** te same `parseReceipt` + setState; goldeny Stage 5d; Info.plist już OK.
5. **Pytania:** zamknięte GO. Smoke Railway — Twój wynik.

Backend: **nie** ruszany. Railway: **nie dotyczy**.

**REVIEW GATE (C12):** **NIE**.

---

## STOP — PDF (C5)

### Werdykt z kodu (inventory §5 OCR + §11 web-only)

| Warstwa | Stan PDF w OCR |
|---|---|
| Inventory | „PDF in OCR: **nie znaleziono wsparcia** (picker tylko obrazy)” |
| Front picker | `ReceiptAttachmentPicker._pickFromGallery` → `allowedExtensions` **bez** `pdf` (jpg/jpeg/png/webp [+ heic/heif na native]) |
| Front OCR | **brak** `dart:html` / `pdf.js` / `kIsWeb` specjalnie dla PDF OCR |
| Backend | `detectReceiptImageType` — tylko JPEG/PNG/WEBP; probe `%PDF…` → `receipt_unsupported_format` |
| Mock | `finanse-E.html` ma `accept="image/*,application/pdf"` — **aspiracja**, nie produkcja |
| `main` (web prod tree) | ten sam picker bez PDF + ten sam `POST /finances/receipts/parse` |

**To nie jest „web-only, pada na iOS”.** PDF OCR **nie ma** na webie ani na iOS. Plan C5 zakładał, że „już działa na web” — **w kodzie to nieprawda** dla PDF (dla **zdjęcia** — tak, shared backend OCR).

### Opcje dla Kingi (effort / risk)

| | Opcja | Effort | Risk | Co robi |
|---|---|---|---|---|
| **A** | **Photo-only w 5d** (zalecane na teraz) | **S** | **NISKIE** | Restyle OCR sheet jak mock (drop zone / copy „odczytana kwota”); prefill **tylko kwota**; PDF **odłożyć** (osobny stage / backlog). Bez backendu. |
| **B** | **PDF → obraz po stronie klienta**, potem istniejący OCR | **M** | **ŚREDNIE** | iOS (i ewentualnie shared) render pierwszej strony PDF → JPEG ≤512 KB → `/finances/receipts/parse`. **Bez** zmiany backendu. Multipage/skany złe jakościowo. Wspólny kod wymaga ostrożności (web nietknięty / `!kIsWeb` albo osobny stub). |
| **C** | **Backend PDF OCR** (poppler/pdf→image + Tesseract) | **L** | **WYSOKIE** | Nowy format na API, flaga (5e?), Railway = deploy. Wykracza poza „App only”; wpływa też na web. |

**Kod używany przez web (`main` / Netlify) w tym Turn A nie jest zmieniany.** Turn B startuje dopiero po `GO stage 5d` + wyborze A/B/C.

---

## 1) Git gate

- `git fetch`: OK  
- Working tree Turn A: **czyste** (przed zapisem tego raportu)  
- Checkout: `rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `rebrand/integration` | `d56766379bb0c2c25a3a446796b02ecb6eeefa78` | 2026-11-29 21:56:33 +0100 | Merge pull request #19 …/rebrand/stage-5b |
| `main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |
| `mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |

Divergence:

- `rebrand/integration..main` => **0**  
- `rebrand/integration..mobile/main` => **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Turn B (po GO + opcji): utworzy **`rebrand/stage-5d` from `rebrand/integration`**.

iOS verify worktree (poza Desktop / codesign):  
`~/development/Coparentes-App-stage-5d-verify` @ `d567663` (detached) + lokalny `GoogleService-Info.plist` (gitignored, skopiowany z 5b-verify — **nie czytany / nie commitowany**).

---

## 2) Jak dziś czytana jest kwota (VERIFY)

```
UI: Finanse → „Skanuj paragon” / AddExpenseSheet(ocrMode)
  → ReceiptAttachmentPicker.pickReceiptImage(camera|gallery)
  → compress JPEG ≤ 512 KB (client, package:image)
  → FinanceProvider.parseReceipt
  → FinanceRepository POST /finances/receipts/parse { contentBase64, mimeType }
  → backend receiptOcr.js: Tesseract.recognize → parseReceiptText
  → ReceiptParseResult { title?, amount?, category?, date?, confidence }
  → sheet setState: wypełnia title, amount, category, date
```

| Pytanie | Odpowiedź z kodu |
|---|---|
| Backend OCR vs client-side? | **Backend** (`tesseract.js`). Client tylko pick + compress + POST. |
| Shared vs web-only? | **Shared** (ten sam sheet/repo). `kIsWeb` tylko: web → gallery zamiast camera (`finance_screen.dart` + picker). |
| Co prefilluje UI dziś? | **title + amount + category + date** (nie „tylko kwota”) |
| Demo? | OCR **zablokowane** snackbarem: „OCR paragonu wymaga konta produkcyjnego…” |
| Info.plist iOS | Już jest: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`. **Brak** osobnego PDF/document picker key (niepotrzebne przy photo-only). |

---

## 3) VERIFY — iOS simulator

**Środowisko:** Coparentes F1 iPhone (iOS 27.2, booted) · build z worktree `stage-5d-verify` @ `d567663` · `API_BASE_URL` → Railway prod (jak F1 smoke).

| Krok | Wynik |
|---|---|
| `flutter devices` widzi F1 | OK |
| `flutter run` na F1 | OK (po skopiowaniu gitignored `GoogleService-Info.plist`) |
| Screenshot launch (login) | OK — `/tmp/stage5d-verify/01-launch.png` (nie commitowane) |
| Widget probe OCR sheet (`initialOcrMode: true`) | **All tests passed** — widać aparat + „Dodaj załącznik”; **brak** tekstu PDF; demo blokuje parse snackbarem |
| Photo → OCR → amount z `test-rebrand-*` | **NOT RUN** — loginy w `release-backend.md` puste; Device Hub AX nie dał tapów w glass sim w tym Turn A |
| PDF → OCR na iOS | **FAIL by design** (picker bez PDF; backend reject) — patrz STOP |

Kompensacja z kodu (gdyby live smoke był): ten sam `POST /finances/receipts/parse` co web; photo path **nie** jest web-only.

---

## 4) ALLOWED LIST (Turn B — zależy od opcji)

### Wspólne (opcja A lub B/C po decyzji)

| Plik | Cel |
|---|---|
| `docs/rebrand/impact-stage-5d.md` | ten raport |
| `lib/features/finance/widgets/add_expense_sheet.dart` | presentation OCR / copy; prefill **tylko amount** (po Q2); bez zmiany save/API |
| `lib/l10n/en_overlay.dart` | EN dla nowych/zmienionych stringów PL |
| `test/goldens/stage_5d_receipt_ocr_test.dart` (+ goldens) | golden variants 360/390/430 + textScale 1.3/2.0 dla OCR sheet |
| `integration_test/screenshots_test.dart` | tylko jeśli trzeba dotrzeć do OCR sheet w AFTER shots |

### Opcja A (photo-only) — dodatkowo

| Plik | Cel |
|---|---|
| `ios/Runner/Info.plist` | **prawdopodobnie bez zmian** (stringi kamery/galerii już są) — lista w raporcie; edycja tylko jeśli brakuje |

### Opcja B (PDF→image client) — dodatkowo (po GO na B)

| Plik | Cel |
|---|---|
| `lib/services/receipt_attachment_service.dart` | dopisać `pdf` do extensions **tylko native** (`!kIsWeb`) + render 1. strony → JPEG; **nie** ruszać gałęzi web bez osobnej decyzji |
| `pubspec.yaml` | zależność renderu PDF (np. `printing` / `pdfx` — wybrać w Turn B) |
| `ios/Runner/Info.plist` | tylko jeśli nowy picker wymaga nowego usage string |

### Opcja C

Osobny plan + backend PR + flagi — **poza** samym App-only 5d; wymaga osobnego GO.

### Poza listą = violation

- `web/**`, `netlify.toml`, `scripts/netlify-build.sh`, `main`  
- backend (przy A/B)  
- DEAD `lib/screens/finance/**`  
- modele / status wydatku / hash / settle  

---

## 5) Symbol usage (LIVE only)

| Symbol | Usages |
|---|---|
| `AddExpenseSheet` / `_pickAndParseReceipt` | `add_expense_sheet.dart`; launch z `finance_screen.dart` `_addExpense` / `_QuickActions.onScan` |
| `ReceiptAttachmentPicker.pickReceiptImage` | tylko `add_expense_sheet.dart` |
| `ReceiptParseResult` / `PendingReceiptImage` | `receipt_attachment_service.dart`; `finance_repository.dart`; `finance_provider.dart`; sheet |
| `FinanceProvider.parseReceipt` | sheet → repository |
| `FinanceRepository.parseReceipt` | `POST /finances/receipts/parse` |
| Backend `parseReceiptImage` | `src/routes/finances.js` + `receiptOcr.js` + `receiptParser.js` (tests: `receiptOcr.test.js`, `receiptParser.test.js`) |
| Strings OCR | PL w sheet + `en_overlay.dart` (`Skanuj paragon`, `Odczytuję paragon…`, błędy `receipt_*`, …) |
| `kIsWeb` OCR | `finance_screen.dart` (autoLaunchSource); `receipt_attachment_service.dart` (camera→gallery na web) |

**Turn B nie zmienia** sygnatur provider/repository/API przy opcji A.

---

## 6) Web impact

- PR target: **`rebrand/integration` only** — nic nie idzie na `main` / Netlify.  
- Shared sheet: zmiana presentation/prefill **jest w tym samym pliku**, którego używa też web w tym monorepo; produkcja web = `main` (obecnie bez tej zmiany).  
- Q2: jeśli chcesz zero zmiany zachowania web nawet w przyszłości na tym tree → `!kIsWeb` guard.  
- PDF: na web dziś też **brak** — opcja A nic nie obiecuje webowi; B/C trzeba osobno.

---

## 7) Dependent tabs / features

| Obszar | Impact |
|---|---|
| Start | brak |
| Czat | brak (PDF w wiadomościach = inny serwis) |
| Kalendarz | brak |
| Finanse | OCR sheet + quick action „Skanuj paragon” |
| Dokumenty/Eksport | Documents już przyjmują PDF — **osobna** ścieżka, nie OCR wydatku |
| Dziecko | brak (OCR `requireParentRole`) |
| Ustawienia | brak |
| Login / onboarding / recovery | brak |
| Demo / seed | OCR nadal zablokowane w demo (zachować) |
| Offline / E2E / push | brak |
| EN overlay | tak, jeśli nowe stringi |
| Analytics | brak nowych eventów |

---

## 8) Risk level

- **Opcja A (photo presentation + amount-only):** **LOW**  
- **Opcja B (client PDF→image):** **MEDIUM**  
- **Opcja C (backend PDF):** **HIGH** (API/format/deploy)

HIGH triggers z protokołu (models/API/DB/auth/encryption/payments) — **nie** dla A.

---

## 9) Tests — coverage & gaps

**Istniejące**

- Backend: `receiptParser.test.js`, `receiptOcr.test.js` (formaty obrazów)  
- Front: brak dedykowanego testu OCR sheet; golden `stage_5b_split_selector_test.dart` pompował `AddExpenseSheet` **bez** OCR mode  
- Ephemeral probe Turn A: OCR mode UI + demo block — **passed** (usunięty, nie w repo)

**Baseline Turn A (integration @ `d567663`)**

```
flutter analyze → 258 issues found. (ran in 3.5s)
  (0 × error • ; pre-existing info/warning — nie naprawiane)
flutter test → +322 -2: Some tests failed.
Failing (pre-existing, nie fixowane):
  - test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  - test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```

**Gaps do wypełnienia w Turn B (opc A)**

- Golden OCR sheet (widths + textScale)  
- Asertacja: po mockowanym `parseReceipt` w kontrolerze kwoty jest amount; title/category/date **nie** nadpisane (jeśli GO na „tylko kwota”)  
- Lista zmienionych asercji w PR  

Backend `npm test`: **NOT RUN** (backend nietknięty).

---

## 10) Info.plist — lista (Turn B wiring)

Już obecne (nie brakuje dla photo):

1. `NSCameraUsageDescription` — „Aparat służy do skanowania paragonów.”  
2. `NSPhotoLibraryUsageDescription` — „Galeria służy do wyboru zdjęć paragonów i załączników.”  
3. `NSPhotoLibraryAddUsageDescription` — „Zapis eksportów i pobranych plików.”  

Przy opcji A: **brak obowiązkowych dopisek**. Przy B: ocenić, czy file picker PDF wymaga dodatkowego stringa (zwykle nie na iOS dla `UIDocumentPicker`).

---

## 11) Open questions / notes

- Mock vs kod: mock = PDF + tylko kwota; kod = image + wiele pól.  
- `Dodaj załącznik` dziś = galeria obrazów, nie PDF.  
- C5 plan text „works on the web” dotyczy **photo OCR**, nie PDF — potwierdzone inventory + `main` tree.

---

## 12) Turn B — wykonanie (opcja A)

### Zmiany (ALLOWED LIST)

| Plik | Zmiana |
|---|---|
| `lib/features/finance/widgets/add_expense_sheet.dart` | Drop-zone OCR (dashed olive), przyciski aparat/galeria, wynik OCR jako wiersz z thumbs; hint „odczytana, do sprawdzenia” na kwocie. Prefill **bez zmian**. |
| `lib/l10n/en_overlay.dart` | EN: drop-zone title, galeria, confirm hint, amount hint |
| `test/goldens/stage_5d_receipt_ocr_test.dart` + `test/goldens/stage_5d/*.png` | 360/390/430 + ts 1.3/2.0 |
| `docs/rebrand/impact-stage-5d.md` | ten raport |
| `ios/Runner/Info.plist` | **bez zmian** (stringi już były) |
| `integration_test/screenshots_test.dart` | **NOT RUN / nie zmieniany** — OCR sheet nie w skrypcie 0c; goldeny Stage 5d pokrywają UI |

### Assertions zmienione/dodane (lista do PR)

- Nowe: OCR sheet finds `Wydatek z paragonu`, drop title, `Zrób zdjęcie aparatem`, `Wybierz z galerii`, brak `PDF`, golden match ×5.
- **Żadnych** istniejących asercji OCR/prefill nie osłabiono.

### Baseline po Turn B

```
flutter analyze (changed files) → 0 new errors (1 pre-existing use_key_in_widget_constructors info on AddExpenseSheet)
flutter test → +327 -2 (same 2 pre-existing fails as Turn A)
stage_5d + stage_5b goldens → All tests passed
```

### Screenshots integration_test BEFORE/AFTER

**NOT RUN** — Device Hub AX nie otworzył glass sim w Turn A; skrypt 0c nie dochodzi do OCR mode. Kompensacja: goldeny Stage 5d + Kinga SIMULATOR CHECK + jej smoke `test-rebrand-*`.

### Prefill (potwierdzone GO)

Nadal: title, amount, category, date — **nie** tylko amount.
