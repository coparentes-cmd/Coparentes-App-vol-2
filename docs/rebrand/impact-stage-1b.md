# Stage 1b — Impact report (Turn A, analysis only)

**Turn:** A only (no code yet)  
**Date:** 29 Nov 2026  
**Analyzed from:** workspace on `rebrand/stage-1a` (clean); gate refs = `origin/*`  
**Prerequisite:** Stage 1a merged into `rebrand/integration` (#12) — confirmed (`200164a…`).

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** pierwszy **widoczny** rebrand — jasny motyw (krem/oliwkowy/terracotta), kwadratowe karty/inputy, wspólne widgety bez gradientów; w Ustawieniach znikają przełącznik ciemnego i wybór koloru (preferencje na serwerze bez zmian).
2. **Ryzyko:** **ŚREDNIE** (ThemeData + shared widgets + resolution `AppColorScheme`; bez API/DB; ale globalna zmiana wyglądu + `@Deprecated` na starych stałych).
3. **Co mogłoby się zepsuć:** kontrast/czytelność na wszystkich tabach; dolny nav nadal z ikonami (C9 pełny wymaga `parent_dashboard` poza listą); lawina `deprecated_member_use` w analyze; Czat/Dokumenty tylko „przy okazji” z Theme (C13).
4. **Zapobieganie:** tylko ALLOWED LIST; EXCEPTIONS bez mapowania kolorów; message_* bez logiki; `themeMode` force light bez zapisu; testy parse `AppColorScheme` + theme goldens; baseline faili nie ruszamy.
5. **Pytania do Kingi (numerowane):**
   1. **C7/C8** — potwierdzasz default: ukryć picker koloru + ukryć „Tryb ciemny” + `ThemeMode.light` na sztywno (bez zmiany preferencji na serwerze)?
   2. **`AppColorScheme` resolution** — wszystkie 6 wartości (`teal`…`green`) mają dawać **ten sam** brand primary (`BrandTokens.action` + te same light/swatch), czy różne tokeny brandowe (np. acqua / solace) przy ukrytym pickerze?
   3. **C9 bottom tabs** — `parent_dashboard.dart` / `child_dashboard.dart` są **poza** ALLOWED LIST. W 1b tylko `BottomNavigationBarTheme` + `FloatingBottomNavShell` (paper, radius 0, kolory active/muted; **ikony zostają**). Pełne „same słowa + underline solace” w osobnym stage / rozszerzeniu listy — OK?
   4. **Mapowanie luk** — inventory §4 nie ma 1:1 dla wszystkich stałych `AppTheme`. Proponuję tabelę w §3b poniżej (m.in. `accentColor`→`acqua`, `errorColor`→`action`, `childColor`→`solace` wg promptu 1b, `brandHeaderBlue`→`headerParentA`). Zatwierdzasz tę tabelę?
   5. **`@Deprecated` vs analyze** — oznaczenie stałych `@Deprecated` wygeneruje setki nowych **info** `deprecated_member_use` poza ALLOWED LIST (call site’ów nie ruszamy). Akceptujesz wzrost liczby issues analyze, czy wolisz `@Deprecated` + tymczasowy ignore w `analysis_options` (ten plik **nie** jest na liście — wymagałby rozszerzenia)?
   6. **Fonty w ThemeData** — przełączyć `fontFamily` / textTheme na **HankenGrotesk + Newsreader** (`BrandText`), czy zostawić **DMSans** w Theme do późniejszego stage (tokeny kolorów już brandowe)?
   7. **Goldeny** — lokalnie **brak** PNG w `test/goldens/**` (tylko manifest 0c). W Turn B: **dodać** nowe goldeny Theme/shared (np. card/button/input/nav shell + settings appearance po hide) pod `test/goldens/**` i je listować w PR — OK?
   8. **ALLOWED LIST Turn B** — dodać `docs/rebrand/impact-stage-1b.md` oraz `lib/features/settings/settings_screen.dart` (**tylko** ukrycie picker + dark toggle, bez innych zmian)? Messaging widgets `lib/widgets/message_*`: **nie edytować** w 1b (tylko efekt Theme, C13) — OK?

---

## 1) Git gate

- `git fetch`: OK
- Working tree: **czyste** (`git status --porcelain` puste)
- Stage 1a: **domknięte** na `origin/rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `200164a94e42e1506acc0a9b74b298bdc2ccf32a` | 2026-11-29 17:14:08 +0100 | Stage 1a: brand tokens and bundled fonts (no visible change) (#12) |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 from …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:
- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Backend: Stage 1b **nie** rusza backendu. Railway auto-deploy: nie dotyczy (brak PR backend).  
Uwaga lokalna: bieżący branch workspace = `rebrand/stage-1a` @ `cd103a7` (impact 1a); Turn B utworzy **`rebrand/stage-1b` from `origin/rebrand/integration`**.

---

## 2) ALLOWED LIST (Turn B)

Tylko te ścieżki wolno tworzyć/zmieniać (po GO + odpowiedziach na pytania):

| Path | Action / scope |
|---|---|
| `lib/theme/app_theme.dart` | Light `ThemeData` z `BrandTokens` / (opcjonalnie) `BrandText`; stare stałe → jeden token + `@Deprecated`; `brandGradient` / `softShadow` / radius aliasy; **`buildDark` zostaje** (C8) |
| `lib/models/app_color_scheme.dart` | **tylko** resolution `primary` / `light` / `swatch` → brand palette; enum names + API `.name` bez zmian |
| `lib/widgets/**` | Shared presentation → brand (radius 0, paper/hair, bez soft shadow / brand gradient). **Nie** zmieniać messaging-specific **logiki**. **EXCEPTIONS** (inventory): `cookie_consent_banner.dart` — bez przepinania semantycznych kolorów cookies na CTA. Preferencja Turn B (pyt. 8): **nie edytować** `message_*.dart` (C13) |
| `lib/main.dart` | **tylko** `themeMode: ThemeMode.light` (force; nie czytać `ap.themeMode` do MaterialApp). Bez innych zmian |
| `lib/features/settings/settings_screen.dart` | **hide only:** sekcja wyboru koloru + switch „Tryb ciemny” (pyt. 8). Bez zmiany `setThemeMode` / `setColorScheme` API |
| `test/goldens/**` | Nowe / update goldenów Theme & shared (lista w PR, pyt. 7) |
| `test/theme/**` | Testy ThemeData / deprecated aliases / `AppColorScheme` parse+resolution |
| `docs/rebrand/impact-stage-1b.md` | Ten raport + raw summaries po Turn B (pyt. 8) |

**Poza listą = violation.** W szczególności **nie** w 1b:
- `lib/features/parent/parent_dashboard.dart`, `lib/features/child/child_dashboard.dart` (pełne C9 words-only)
- `lib/screens/auth/role_selection_screen.dart`, `child_onboarding_sheet.dart`, `consent_registration_screen.dart` (EXCEPTIONS / owning stages; call sites `brandGradient` poza shared zostają)
- `lib/providers/**`, serializers, backend, `web/**`, `netlify.toml`, `scripts/netlify-build.sh`, `main`

Widgety w `lib/widgets/` (LIVE inventory) — kandydaci do prezentacji (nie-messaging):

- `brand_widgets.dart` — **musi**: usunąć użycie `brandGradient` / glow orbs / softShadow → flat brand
- `floating_bottom_nav_shell.dart` — capsule → radius 0, paper, bez `AppShadows.nav`
- `parent_tab_scaffold.dart` — header/surface z tokenów (nadal wspólny shell)
- `common_widgets.dart`, `consent_widgets.dart`, `registration_consent_panel.dart`, `offline_status_banner.dart`, `pin_lock_overlay.dart`, `trial_ending_banner.dart`, `mobile_onboarding_chrome.dart`, `language_flag.dart`, `app_content_shell.dart`, `app_lifecycle_refresher.dart`
- kalendarz shared: `google_style_month_calendar.dart`, `booking_style_calendar_picker.dart`, `mini_calendar_date_sheet.dart`, `custody_schedule_wizard.dart` — tylko kolory/radius z tokenów / Theme; **bez** zmiany logiki custody
- `cookie_consent_banner.dart` — EXCEPTION: nie mapować na action CTA
- `message_*.dart` — **preferowane: zero edycji** (C13)

---

## 3) Symbole do zmiany + usage map (LIVE)

### 3a) Theme / entry

| Symbol | Plik | Zmiana 1b | Usages (`lib/`+`test/`+`integration_test` file count) |
|---|---|---|---|
| `AppTheme.buildLight` | `app_theme.dart` | przebudowa z `BrandTokens` (bg/paper/action/olive/hair/radius 0, buttons, inputs, chips, dividers, dialogs, sheets, snackbars, bottom nav theme, tabs per C9 **w Theme**) | **2** pliki (`main.dart`, `child_dashboard_profiles_test.dart`) |
| `AppTheme.buildDark` | `app_theme.dart` | **bez zmian zachowania** (zostaje w kodzie; nieużywany gdy force light) | **1** (`main.dart` nadal przekazuje `darkTheme:`) |
| `AppTheme.lightTheme` | `app_theme.dart` | alias → light z tokenów | **0** |
| `MaterialApp.themeMode` | `main.dart` | `ThemeMode.light` na sztywno | jedyny call site w `CoparentesApp` |
| `MaterialApp.theme` / `darkTheme` | `main.dart` | bez zmiany API; nadal `buildLight/Dark(ap.colorScheme.primary)` — po C7 primary i tak brand | jak wyżej |
| `AppProvider.themeMode` / `setThemeMode` / `toggleTheme` | `app_provider.dart` | **nie ruszamy** (poza listą); stored preference bez zmian | LIVE |
| `SwitchTile` „Tryb ciemny” | `settings_screen.dart` | **ukryć** UI | UI only |
| Color picker Wrap `AppColorScheme.values` | `settings_screen.dart` | **ukryć** UI | UI only |

### 3b) Stare stałe → JEDEN token (`BrandTokens`) + `@Deprecated`

Źródło inventory §4 + jawne mapowanie promptu 1b (`parentAColor`→`parentA`, `parentBColor`→`parentB`, `childColor`→`solace`).  
**Propozycja uzupełnień luk** (pyt. 4) — Live token names = `BrandTokens.*` z Stage 1a:

| OLD (`AppTheme`) | NEW (`BrandTokens`) | File-count usages (przybliżone) | Uwagi |
|---|---|---|---|
| `primaryTeal` | `action` | 33 | inventory: Action.Primary |
| `parentAColor` | `parentA` | 10 | prompt 1b |
| `parentBColor` | `parentB` | 11 | prompt 1b |
| `childColor` | `solace` | 7 | prompt 1b (nadpisuje inventory „Brand.Child”) |
| `surfaceColor` | `bg` | 9 | inventory Surface.Default |
| `cardColor` | `paper` | 0 (+ Theme) | inventory Surface.Card |
| `textPrimary` | `ink` | 54 | |
| `textSecondary` | `muted` | 73 | |
| `dividerColor` | `hair` | 27 | |
| `errorColor` | `action` | 43 | propozycja (brak red w brand; destructive = secondary) |
| `warningColor` | `warn` | 12 | |
| `successColor` | `plus` | 31 | |
| `accentColor` | `acqua` | 8 | propozycja |
| `brandHeaderBlue` | `headerParentA` | 3 | propozycja |
| `coralColor` | `rejectSoft` | 7 | propozycja (było „conflict/coral”) |
| `yellowColor` | `solace` | 1 | propozycja |
| `purpleColor` | `gold` | 6 | propozycja |
| `primaryDark` | `olive` | 0 | propozycja |
| `primaryLight` | `cream` | 0 | propozycja |
| `textHint` | `muted` | 25 | propozycja (ten sam token co secondary; albo soft — brak osobnego) |
| `immutableBadge` | `acqua` | 1 | propozycja |
| `highConflictColor` | `action` | 3 | propozycja (= coral alias historycznie) |
| `observerColor` | `muted` | 1 | propozycja |
| `brandGradient` | — | 3 pliki lib (definicja + 2 auth screens poza listą) + `BrandGradientPill` | Usunąć użycie w **shared** (`brand_widgets`); stała `@Deprecated` → np. solid `action`/`creamLight` bez gradientu albo pojedynczy color stop |
| `softShadow` | `const <BoxShadow>[]` | 6 | guidelines: no shadows |
| `onBrandFill` | → `actionFg` gdy fill==action / parentA… | 1 (`parent_tab_scaffold`) | dostosować do brand fills |
| `radiusMd` / `radiusLg` / `radiusXl` | `BrandTokens.radius` (0) | 1+1+0 | aliasy |

**EXCEPTIONS — call sites poza 1b (nie ruszamy plików):**
- `lib/screens/auth/role_selection_screen.dart`
- `lib/features/child/child_dashboard.dart` (animated gradient header)
- `lib/widgets/cookie_consent_banner.dart` (semantyka cookies)
- Auth screens używające `AppTheme.brandGradient` bezpośrednio: `consent_registration_screen.dart`, `child_onboarding_sheet.dart` — poza listą; po `@Deprecated` tylko warning analyze

### 3c) `AppColorScheme` (C7) — LIVE

| Symbol | Plik | Zmiana | Usages |
|---|---|---|---|
| enum `AppColorScheme` { teal, blue, purple, rose, amber, green } | `app_color_scheme.dart` | **nie** remove/rename | serializers + provider + settings + user model |
| `AppColorSchemeExt.primary` / `light` / `swatch` | tamże | wszystkie → brand palette (pyt. 2) | settings UI (ukrywane), `AppProvider.primaryColor`, `buildLight(primary)` |
| `label` | tamże | opcjonalnie bez zmian (UI ukryte) | settings |
| `colorSchemeFromApi` / `colorSchemeToApi` | `api_serializers.dart` | **nie ruszamy** (poza listą); `.name` nadal `teal`… | auth update |
| Backend `colorScheme` | backend serializers/auth | **nie ruszamy** | appearance-profile = to pole (inventory §3) |

Test wymagany: każdy stored enum value nadal parse (`colorSchemeFromApi('teal'|…|'green')` + resolution brand).

### 3d) Shared widgets — kluczowe symbole

| Symbol | Plik | Zmiana 1b |
|---|---|---|
| `BrandBackdrop` | `brand_widgets.dart` | flat `bg` / `paper`; usunąć glow orbs / gradient |
| `BrandCard` | `brand_widgets.dart` | radius 0, hairline border, no shadow |
| `BrandGradientPill` | `brand_widgets.dart` | bez `brandGradient` (solid action lub outline); call site w OTP **poza** listą nadal kompiluje |
| `BrandLogo` | `brand_widgets.dart` | kolory text → ink; bez hard-coded poza tokenami |
| `FloatingBottomNavShell` | `floating_bottom_nav_shell.dart` | paper, radius 0, bez shadow; **bez** zmiany widget type / semantics |
| `ParentTabScaffold` / header pills | `parent_tab_scaffold.dart` | token colors; tabs indicator per Theme/C9 gdzie lokalnie |

### 3e) Cel ThemeData (light) — checklist promptu

- scaffold/background = `bg`
- `ColorScheme`: primary=`action`, onPrimary=`actionFg`/`creamLight`, secondary/outline=`olive`, surface=`paper`/`bg`, error per mapowania
- AppBar: brand (nie stary teal header) — uwaga: wiele ekranów omija AppBar przez `ParentTabScaffold`
- Cards: elevation 0, radius 0, hairline (`hair`)
- Buttons: primary filled action/creamLight; secondary outline olive
- Inputs: 1 px olive, paper fill, radius 0
- Chips/tags, dividers, dialogs, bottom sheets, snackbars
- NavigationBar / BottomNavigationBarTheme: active bold + kolor solace (underline 2 px — częściowo Theme / lokalny shell; pełne words-only = pyt. 3)
- TabBar: per Decisions C9 (nie stary white-pill na blue header)

---

## 4) Web impact

- Praca tylko na `rebrand/stage-1b` → PR do `rebrand/integration`.
- **Nic nie trafia na `main`** (zakaz push/merge/PR do `main`).
- Kod Theme/widgets jest **współdzielony** z webem na branchu mobile — po merge do `integration` web **na Netlify/`main` bez zmian**. Gdy kiedyś SYNC/rebrand web: Theme 1b będzie widoczny — to świadomy efekt forku (C18).
- Pytanie (nie robimy w 1b): czy web kiedykolwiek potrzebuje dark theme toggle zanim powstanie dark spec? → poza zakresem.

---

## 5) Zależne taby / features (regresja?)

| Obszar | Wpływ 1b |
|---|---|
| Start | **TAK** — Theme + shared shell/cards; kolory CTA/header zmienione |
| Czat | **tylko automatyczny Theme** (C13); `message_*` bez edycji logiki |
| Kalendarz | Theme + shared calendar widgets (kolory/radius); logika custody bez zmian |
| Finanse | Theme (karty/chipy Material); ekrany finance poza listą — stare `AppTheme.*` call sites dostaną nowe kolory przez aliasy deprecated |
| Dokumenty/Eksport | Theme auto (C13); ekrany poza listą |
| Dziecko (child login / dashboard) | Theme; child_dashboard EXCEPTION kolorów/gradientu — nie edytujemy pliku |
| Ustawienia (appearance) | **ukrycie** dark + color picker; reszta settings bez zmian |
| login/registration/onboarding/recovery | Theme global; login shell EXCEPTION bez edycji pliku; możliwe niespójności starych gradientów vs nowy Theme do Stage auth |
| demo mode & demo seed | bez zmian logiki |
| offline sync | bez zmian; banner shared może dostać kolory tokenów |
| E2E encryption | bez zmian |
| push notifications | bez zmian |
| English overlay | bez zmian stringów (hide UI, nie nowe copy) |
| analytics events | bez zmian nazw eventów |

---

## 6) Risk level

**MEDIUM / ŚREDNIE**

Uzasadnienie: widoczna globalna zmiana Theme + shared widgets; `AppColorScheme` resolution (appearance) bez zmiany kontraktu API; auth/E2E/DB nietknięte.  
Nie HIGH: brak zmian serializerów/API/DB/auth/encryption/payments/onboarding state machine.

Podbicie ryzyka jeśli: (a) pełne C9 wymagałoby dashboard poza listą, (b) `@Deprecated` łamie CI „0 new analyze issues” bez decyzji Kingi (pyt. 5), (c) przełączenie fontów Theme na Newsreader/Hanken bez goldenów.

---

## 7) Testy — pokrycie i luki

### Istniejące (asercje wizualne/string — tylko jeśli konieczne)

- `test/theme/brand_tokens_test.dart`, `brand_text_test.dart` — 1a; zostają
- `test/settings_screen_smoke_test.dart` — otwiera „Wygląd”; po hide picker/dark może wymagać aktualizacji asercji (jeśli test szuka switcha) — **poza** ALLOWED LIST dziś → **pytanie**: czy wolno dodać ten plik do listy przy zmianie asercji hide?
- `test/child_dashboard_profiles_test.dart` — używa `AppTheme.buildLight(AppTheme.primaryTeal)` — kompiluje przez deprecated alias
- Brak testów `AppColorScheme` parse dziś (`test/` grep = 0)
- Goldeny PNG: **brak** lokalnie; manifest `test/goldens/stage_0c_manifest.md`

### Luki do wypełnienia w Turn B

1. `test/theme/`: każdy `AppColorScheme.values` → `colorSchemeFromApi(name)` round-trip + `primary`/`light`/`swatch` ∈ brand palette.
2. `test/theme/`: `buildLight` smoke — scaffold=`bg`, card radius 0, input border olive, elevatedButton = action.
3. `test/theme/`: deprecated aliases wskazują na oczekiwane `BrandTokens` (równość Color).
4. `test/goldens/**`: celowo zaktualizowane / nowe — lista w PR (pyt. 7); warianty width 360/390/430 + textScale 1.3/2.0 wg protokołu dla zmienionych ekranów/widgetów.
5. Settings hide: widget test lub rozszerzenie smoke — **wymaga GO na plik testu** jeśli poza listą.

### Pre-existing failures (nie naprawiamy w 1b)

- `test/recovery_code_onboarding_test.dart` — `Expected: <2>`, `Actual: <null>`
- `test/services/cookie_consent_controller_test.dart` — `Expected: true`, `Actual: <false>`

---

## 8) Baseline (Turn A raw)

`flutter analyze`
```
502 issues found. (ran in 3.0s)
```
(0 errors; 391 warnings; 111 info — pre-existing)

`flutter test`
```
00:12 +252 -2: Some tests failed.
```

Failing tests (pre-existing, same as Stage 0c/1a):
- `test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2`
- `test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner`

Backend `npm test`: **NOT RUN** — Stage 1b nie dotyka backendu.

---

## 8b) Turn B verification (po GO)

Decyzje Kingi: **3× tak** (C7/C8 hide; C9 ikony zostają; wszystkie schemy → brand action) + `GO stage 1b`.

`flutter analyze`
```
501 issues found. (ran in 3.4s)
```
(0 nowych issue względem Turn A 502; −1 info z `activeColor` → `activeThumbColor` w consent_widgets)

`flutter test`
```
00:12 +260 -2: Some tests failed.
```
(+8 = `test/theme/app_theme_stage_1b_test.dart` + `test/goldens/stage_1b_theme_widgets_test.dart`; te same 2 pre-existing failures)

Goldens updated / created (lista):
- `test/goldens/stage_1b/card_buttons_390_1_0.png`
- `test/goldens/stage_1b/card_buttons_360_2_0.png`
- `test/goldens/stage_1b/nav_shell_390_1_0.png`
- `test/goldens/stage_1b/nav_shell_430_1_3.png`

Screenshots iOS BEFORE/AFTER (`integration_test/screenshots_test.dart`): **NOT RUN** — brak uruchomionego iPhone simulatora w tej turze (Device Hub / simctl nie startowany); do uzupełnienia przy SIMULATOR CHECK Kingi albo CI.

Tag rollback: `pre-stage-1b` → `200164a94e42e1506acc0a9b74b298bdc2ccf32a` (`origin/rebrand/integration` tip przed stage).

---

## 9) Plan Turn B (po GO) — skrót

1. Branch `rebrand/stage-1b` from `origin/rebrand/integration`.
2. Tag `pre-stage-1b` na tipie integration (przed prośbą o merge).
3. `app_theme.dart` light z tokenów; deprecate aliases; dark zostaje.
4. `app_color_scheme.dart` resolution only; hide picker + dark toggle w settings.
5. `main.dart`: `themeMode: ThemeMode.light`.
6. Shared widgets (nie-messaging, nie cookie EXCEPTION colors): radius 0, no gradient/shadow.
7. Testy theme + goldens (lista w PR).
8. `flutter analyze` / `flutter test` — bez nowych faili względem baseline (+ świadome deprecated infos jeśli GO na pyt. 5).
9. Screenshots iOS BEFORE (`integration`) / AFTER (`stage-1b`) → `docs/rebrand/screens/stage-1b/` (Turn B).
10. PR → `rebrand/integration`; merge dopiero po `MERGE OK`.

---

## 10) Open questions (poza numerowanymi)

- Czy po hide całej sekcji „Wygląd” zostaje pusta accordion — ukryć cały accordion „Wygląd”, czy zostawić pusty/tylko nagłówek? (Prompt mówi hide picker + dark toggle; inne appearance items w tej sekcji dziś = tylko te dwa.)
- `BrandGradientPill` używany w OTP: shared widget zmieni wygląd OTP „przy okazji” — akceptowalne w 1b?
- Inventory nadal mówi `Brand.Child` dla `childColor`; prompt 1b mówi `solace` — w raporcie przyjęto **solace** (precedence: stage prompt / Decisions nad inventory draft).
