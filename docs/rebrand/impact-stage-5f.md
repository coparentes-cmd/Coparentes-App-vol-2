# Stage 5f — Impact report (Finance PDF export with filters)

**Turn:** B coding (awaiting push / PR / MERGE OK)  
**Date:** 30 Nov 2026  
**Front base:** `rebrand/integration` @ `8d97bf3a` (2026-11-30 00:07 +0100, Merge PR #21 stage-5e)  
**Branch:** `rebrand/stage-5f`  
**Backend:** **brak PR** (plan §G: 5f medium / backend **no**)  
**LIVE export UI:** `lib/screens/exports/exports_screen.dart`  
**LIVE PDF:** `lib/services/export_pdf_service.dart`  
**DEAD:** `lib/screens/finance/finance_screen.dart` (export-only wrapper — **nie ruszamy**)  
**REVIEW GATE (C12):** **NIE** (app-only; no API/DB/auth contract change planned)

### GO decisions (Kinga, 30 Nov)

1. **YES** — zero backend; filtry/sekcje tylko w kliencie.  
2. **Keep** `_exportFinances` jak dziś (miesiąc, bez checkboxów); pełny filtr w Eksportach.  
3. **(b)** embed paragonów + guardy (checkbox OFF default; progress; compress; „paragon niedostępny”; PDF nie pada).  
4. Defaults: wszystkie ON **oprócz** Zdjęcia paragonów.  
5. **YES** — goldeny sheetu 360/390/430 + ts 1.3/2.0 (demo children).  
6. **YES** — static Hanken Regular/Bold w `assets/fonts/` tylko pod PDF (+ OFL już w licenses); UI Theme bez zmian.

### Git baseline (Turn A)

| Ref | Hash | Date | Note |
|---|---|---|---|
| `rebrand/integration` | `8d97bf3a95ea427ee12e37bd8213b8983f9ad16d` | 2026-11-30 00:07 +0100 | OK |
| `main` | `ec295c7406afa584811843501f21766b57008f80` | 2026-11-12 | ancestor of integration (0 commits ahead) |
| `mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 | ancestor of integration (0 commits ahead) |

Working tree: **clean** (untracked `test/goldens/failures/` removed; will be gitignored in 5f PR).  
SYNC: **nie wymagany**.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** w istniejącym flow „Eksporty → Finanse” pojawią się checkboxy sekcji PDF (podsumowanie/saldo, dzieci, kategorie, lista, komentarze/sporne, zdjęcia paragonów) oraz wybór dziecka i okresu (miesiąc / kwartał / rok / własny). PDF z polskimi ogonkami (font Hanken zamiast Noto).
2. **Ryzyko:** **ŚREDNIE** — logika sekcji PDF + filtry + font; **bez** zmian API/DB (plan: backend no). Wyższe tylko jeśli „Zdjęcia paragonów” wymaga N× GET receipt z Railway.
3. **Co mogłoby się zepsuć:** generowanie PDF (finanse / fullPack), diacritics, szybki eksport z zakładki Finanse, bundle fontów; web dostanie ten sam shared kod dopiero gdy kiedyś zmergujecie rebrand → nie w tej fazie.
4. **Zapobieganie:** filtry i sekcje **po stronie klienta** na istniejącym payloadzie `/exports` (bez nowego endpointu); rozszerzone `export_pdf_service_test`; `.gitignore` na `test/goldens/failures/`; brak push/merge do `main`.
5. **Pytania dla Kingi (poniżej, numerowane 1–6).**

**5e soak (osobno):** flaga `settle_batch` jest **OFF** (brak wiersza w `FeatureFlag` = default off). Deploy PR #4 = merge `b682063…`. Soak 7 dni z flagą OFF → decyzja o włączeniu **tylko** dla `test-rebrand-*` około **7 Dec 2026**. Nie włączamy w 5f.

**Railway / backend 5f:** nie dotyczy (brak PR). Merge backend `main` = auto-deploy — **nie planujemy** żadnego merge backendu w 5f.

---

## 1) Stan dzisiejszy (LIVE, z kodu)

### UI eksportu

- Tab **Eksporty:** `ExportsScreen` → karty `ExportType` → bottom sheet `_ExportConfigSheet` z **Od/Do** + switch „Załącz pliki…” → `ExportsProvider.createExport` → `saveExportAsPdf`.
- Sheet **nie** rozróżnia finansów: te same daty + jeden switch dla wszystkich typów.
- Szybki eksport z **Finanse:** `FinanceScreen._exportFinances` — od 1. dnia miesiąca do dziś, **bez** sheetu filtrów.

### PDF

- `ExportPdfService` ładuje **NotoSans-Regular/Bold** (`assets/fonts/NotoSans-*.ttf`), nie Hanken.
- Finanse = jedna tabela: Data / Tytuł / Kwota / Kategoria / Status. Brak sekcji saldo / dzieci / kategorie / komentarze / paragony.
- Pusty okres: tekst „Brak wydatków.” / „Brak danych w wybranym okresie.”

### Backend export (read-only, bez zmian w 5f)

- `POST /api/exports` body: `type`, `fromDate`, `toDate`, `threadId?` — **bez** childId / sections.
- Finanse: `listExpensesInRange` → `serializeExpense` (`childIds`, `category`, `status`, `note`, `hasReceipt`, `receiptUrl`, **bez** bajtów paragonu).
- Payload zawiera `workspace` (z `getWorkspaceGraph` → m.in. `children`).

### Font Hanken

- W `pubspec.yaml` jest **variable** `assets/fonts/HankenGrotesk[wght].ttf` (rodzina `HankenGrotesk`). Brak osobnych static Regular/Bold TTF pod PDF.

---

## 2) ALLOWED LIST (Turn B — tylko te pliki)

| Path | Akcja |
|---|---|
| `lib/screens/exports/exports_screen.dart` | UI: dla `ExportType.finances` checkboxy + select dziecko + okres; mapowanie okresu → `fromDate`/`toDate` |
| `lib/services/export_pdf_service.dart` | Hanken w PDF; opcje sekcji finansów; filtr dziecka; sekcje z briefu; empty period |
| `lib/providers/exports_provider.dart` | przekazanie opcji finance do `buildPdf` / `saveExportAsPdf` (**bez** zmiany kontraktu API create) |
| `lib/l10n/en_overlay.dart` | EN dla nowych stringów PL w `context.tr()` |
| `test/export_pdf_service_test.dart` | diacritics; każdy checkbox; empty period |
| `.gitignore` | dodać `test/goldens/failures/` (prośba Kingi) |
| `docs/rebrand/impact-stage-5f.md` | ten raport (ew. update po GO) |
| `test/goldens/**` / ewentualny `test/goldens/stage_5f_*_test.dart` | **tylko jeśli** GO na golden sheetu eksportu finansów (pyt. 5) |
| `docs/rebrand/screens/stage-5f/**` | screenshoty BEFORE/AFTER (Turn B after coding) |
| `pubspec.yaml` | **GO #6** — assets static Hanken PDF |
| `assets/fonts/HankenGrotesk-Regular.ttf` | **GO #6** — static Regular (instancja z variable) |
| `assets/fonts/HankenGrotesk-Bold.ttf` | **GO #6** — static Bold |
| `test/goldens/stage_5f_finance_export_sheet_test.dart` | goldeny sheetu |
| `test/goldens/stage_5f/*.png` | golden masters |

**Poza listą = violation.**  
**Nie ruszamy:** `web/**`, `netlify.toml`, `main`, backend, `lib/features/finance/**` (GO #2: quick export bez zmian), messaging/documents poza niezmienionym call site `saveExportAsPdf`.

---

## 3) Symbole / usages (LIVE)

| Symbol | Usages |
|---|---|
| `ExportPdfService.buildPdf` | `exports_provider.saveExportAsPdf`; `test/export_pdf_service_test.dart` |
| `ExportPdfService._loadTheme` / `_textStyle` | tylko wewnątrz `export_pdf_service.dart` |
| `ExportPdfService._buildFinanceSections` | `buildPdf` path `finances` + `fullPack` |
| `ExportPdfService.demoDownloadPayload` / `_demoItems` | provider (demo id); testy |
| `ExportsProvider.createExport` | `exports_screen`, `finance_screen._exportFinances`, `thread_screen` |
| `ExportsProvider.saveExportAsPdf` | `exports_screen` (create + download), `finance_screen`, `thread_screen` |
| `ExportRepository.createExport` | tylko provider — body API bez zmian |
| `_ExportConfigSheet` | tylko `exports_screen.dart` |
| `ExportType.finances` | enums, serializers, exports UI, finance quick export, PDF switch |
| `finance_view_math` (saldo / per-child / category) | dziś UI Finanse; **reuse pure helpers w PDF** jeśli GO (preferowane vs duplikacja) — call z service/test; **nie** zmieniamy API providerów |
| `FinanceProvider.getReceipt` | detail/card UI; ewentualnie embed paragonów (pyt. 3) |
| Stringi PL do EN overlay | nowe etykiety checkboxów/okresów/dziecka |

**Nie zmieniamy:** `exportTypeToApi` / backend `createExportJob` shape; widget keys / analytics names (brak nowych eventów w briefie).

---

## 4) Web impact

- Praca tylko na `rebrand/stage-5f` → PR do `rebrand/integration`. **Nic nie idzie na `main` / Netlify.**
- Shared `export_pdf_service` + `exports_screen` zmienią się na branchu mobile/rebrand; produkcyjny web (`main`) **bez zmian**, dopóki nie zrobicie osobnego SYNC/merge (poza zakresem 5f).
- Pytanie produktowe (nie robimy teraz): czy web kiedyś ma te same checkboxy — **nie w 5f**.

---

## 5) Zależne taby / features

| Obszar | Wpływ |
|---|---|
| Start | Brak |
| Czat | Call site `saveExportAsPdf` bez zmiany zachowania messages |
| Kalendarz | Brak |
| Finanse | Quick export bez sheetu — pyt. 2; saldo w PDF może reuse `finance_view_math` (read-only) |
| Dokumenty / Eksport | **Główny** — sheet + PDF finances |
| Dziecko | Brak (select dziecko = filtr PDF, nie child login) |
| Ustawienia | Brak |
| Login / onboarding / recovery | Brak |
| Demo / seed | Demo payload finance rozszerzyć pod sekcje/testy |
| Offline sync | Export offline queue bez nowych pól API |
| E2E encryption | Brak |
| Push | Brak |
| English overlay | Nowe stringi |
| Analytics | Brak nowych eventów (chyba że Kinga każe — nie planujemy) |

---

## 6) Risk

**MEDIUM** (plan §G).  
Nie HIGH: brak migracji, auth, flag, settle, hash wydatków, zmiany response shape API.

Podbicie do HIGH tylko jeśli: (a) embed bajtów paragonów + nowe zależności od finance API w export path, albo (b) zmiana backend export contract — **nie proponujemy (b)**.

---

## 7) Testy — pokrycie i luki

**Jest:**

- `test/export_pdf_service_test.dart` — non-empty finance PDF; PL chars w messages (tylko że PDF się buduje, bez asercji glyph/Hanken).

**Dodać (brief):**

- diacritics w finance PDF (ąęłńóśźż w tytule/notatce; font Hanken załadowany),
- każdy checkbox sekcji (włączony / wyłączony → obecność/brak treści),
- empty period → komunikat pusty,
- (opcjonalnie) filtr dziecka; okres presets → zakres dat (pure unit jeśli wyciągniemy helper).

**Goldeny ekranu:** brief nie wymaga wprost; protokół mówi o golden variants zmienionych ekranów — **pyt. 5**.

**Baseline Turn A (nie naprawiamy):**

```
flutter analyze → 258 issues found. (ran in 3.6s)   # 0 error • ; warnings pre-existing
flutter test   → +338 -2: Some tests failed.
  - test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  - test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```

Backend `npm test`: **NOT RUN** (backend nietknięty w 5f).

---

## 8) Proponowany zakres techniczny (po GO — nie kodujemy teraz)

1. `_ExportConfigSheet` gdy `type == finances`:  
   - okres: miesiąc / kwartał / rok / własny (własny = obecne Od/Do),  
   - select dziecko: „Wszystkie” + lista z workspace/children,  
   - 6 checkboxów z briefu (domyślnie: wszystkie ON albo Lista+Podsumowanie — **pyt. 4**).
2. `ExportPdfService`: theme z Hanken; `FinanceExportOptions`; sekcje; filtr `childIds`; empty state.
3. „Zdjęcia paragonów”: patrz pyt. 3 (link/hasReceipt vs embed).
4. `en_overlay` + testy.
5. `.gitignore`: `test/goldens/failures/`.

---

## Pytania dla Kingi (GO / NO-GO)

1. **Backend:** potwierdzasz **zero** zmian w backendzie (filtry/sekcje tylko w kliencie na istniejącym payloadzie)? Zakładam **TAK**.
2. **Szybki eksport z Finanse** (`_exportFinances`): zostawić jak dziś (miesiąc, bez checkboxów), czy otwierać ten sam sheet co w Eksportach?
3. **Zdjęcia paragonów:** (a) w PDF tylko adnotacja „paragon: tak/nie” / URL, bez bajtów; (b) dociągać `GET …/receipt` i embed obrazków (wolniej, więcej API). Brief brzmi jak (b) — która opcja?
4. **Domyślne checkboxy** przy otwarciu sheetu: wszystkie włączone, czy sensowny subset (np. Podsumowanie + Lista)?
5. **Goldeny** sheetu eksportu finansów (360/390/430 + textScale): **TAK / NIE** w 5f?
6. **Hanken variable** `HankenGrotesk[wght].ttf` w `package:pdf`: jeśli variable nie ładuje się poprawnie w PDF, wolno w 5f dodać **static** Regular/Bold TTF Hanken do `assets/fonts/` (ALLOWED), bez ruszania UI Theme?

---

## Appendix — Post-deploy check backend PR #4 (read-only, 30 Nov 2026)

| Check | Result |
|---|---|
| PR #4 merge commit | `b682063627ebc849a7460849bcaa2c8ac4083125` (merged 2026-11-29T23:06:42Z) |
| Railway deploy | `86562bc1-…` SUCCESS @ 2026-11-29T23:06:44Z; `meta.commitHash` = **ten sam** merge commit |
| Service | Online · `https://coparentes-backend-production.up.railway.app` |
| `GET /health` | **200** `{"status":"ok"}` |
| `GET /api/health` | **200** production |
| `GET /api/ready` | **200** database ok |
| Migration `20261129230000_settlement_flags_audit` | Deploy log: **Applied**. `prisma migrate status` (public proxy host `centerbeam.proxy.rlwy.net`): **Database schema is up to date!** Row in `_prisma_migrations` finished. Tables `Settlement`, `FeatureFlag`, `AuditLog` exist. |
| Flag `settle_batch` | **OFF** — `FeatureFlag` count **0** (brak wiersza ⇒ `getFeatureFlag` → `state: 'off'`) |
| `GET /api/finances/settlements` (bez tokena) | **401** `missing_token` (auth przed flagą — oczekiwane) |
| `POST /api/finances/settle-batch` (bez tokena) | **401** `missing_token` |
| Authenticated 404 przy OFF | **NOT RUN** — brak loginów `test-rebrand-*` w `release-backend.md` (pola puste). Z kodu: po auth `assertFlagOn` → 404 gdy OFF. |
| Old settle path smoke (`POST …/expenses/:id/status`) | **NOT RUN** na rodzinie testowej (brak credentials). Unauth na legacy path: **401** `missing_token` (trasa żyje, nie 404). |

**5e soak:** flaga OFF od deployu (~30 Nov 00:06 +0100) → **+7 dni ≈ 7 Dec 2026** decyzja o `workspace_ids` tylko dla test family. Nie włączać w trakcie 5f.

---

WAITING FOR KINGA: GO / NO-GO
