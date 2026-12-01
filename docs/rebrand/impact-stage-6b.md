# Stage 6b — Impact report (Turn A)

**Turn:** B — coding after GO  
**Date:** 1 Dec 2026  
**Branch:** `rebrand/stage-6b` from `origin/rebrand/integration` @ `3837f78`  
**Backend:** **brak**  
**REVIEW GATE:** **NIE**

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** Ustawienia = 5 grup + sub-ekrany, nagłówek olive/ink, bez tabów; martwe switchе i fake billing usunięte; „Nowe wiadomości” zapamiętane; Konto ma „Kod odzyskiwania” (bez PIN).
2. **Ryzyko:** **ŚREDNIE**
3. **Co mogłoby się zepsuć:** `SettingsFocus` / wylogowanie / usuwanie konta / HC / zgody
4. **Zapobieganie:** te same handlery + testy widget/golden
5. **Odpowiedzi Kingi (1 Dec 2026):**
   1. Kod odzyskiwania: **TAK**
   2. Blokada PIN: **NIE**
   3. `package_info_plus`: **TAK**
   4. Tytuł **30 px** (wyjątek stage / mock)
   5. Header `BrandTokens.olive` (= ink): **TAK**
   6. `createdAt` jako data dołączenia: **TAK**
   7. `SettingsFocus` → push Rodzina: **TAK**
   8. Persist w `AppProvider`/`_preferences`: **TAK**
   9. Screenshots script: **TAK**

---

## 1) Git gate

- `git fetch --all --prune`: OK
- Working tree: **czyste** (`git status --porcelain` puste)
- Current branch: `rebrand/integration` (= `origin/rebrand/integration`)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `3837f782eab3b35b5a90d4a39223229d069582c6` | 2026-12-01 00:08:42 +0100 | Merge pull request #32 from …/rebrand/teal-7 |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 from …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:
- `rebrand/integration..origin/main` => **0**
- `rebrand/integration..origin/mobile/main` => **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Stage 6 (auth restyle) jest już na integration (`Merge pull request #23 …/rebrand/stage-6`). Stage 6b może startować.

Backend: Stage 6b **nie** rusza backendu. Railway auto-deploy przy merge backend `main`: **nie dotyczy**.

Turn B utworzy **`rebrand/stage-6b`** from `origin/rebrand/integration` (po `GO stage 6b` + odpowiedziach).

---

## 2) LIVE confirmation (inventory)

| Path | Status |
|---|---|
| `lib/features/settings/settings_screen.dart` | **LIVE** (~1355 LOC; accordion iOS-style) |
| `lib/screens/settings/settings_screen.dart` | **DEAD WRAPPER** — tylko `export` LIVE; **nie edytować osobno** |
| `lib/screens/settings/privacy_consents_section.dart` | **LIVE** (importowany z features settings) |
| `lib/features/settings/widgets/**` | **LIVE** (tiles, sheets, children section, PIN sheets) |
| `lib/features/settings/sections/**` | **nie istnieje** — do utworzenia w Turn B |
| `lib/features/settings/generate_recovery_code_flow.dart` | LIVE helper, **niepodpięty** do UI Settings |
| Entry points | `dashboard_home.dart` → `SettingsScreen()`; `onboarding_tour_card.dart` → `SettingsFocus.parentInvite` |

---

## 3) ALLOWED LIST (Turn B)

### 3a) Core UI

| Path | Scope |
|---|---|
| `lib/features/settings/settings_screen.dart` | Main: olive header, 5 group rows, Wyloguj / Usuń konto / wersja; usunięcie accordion + placeholderów + martwych switchy + Currency; `SettingsFocus` → push Rodzina + scroll/open; te same handlery. |
| `lib/features/settings/sections/**` (new) | Sub-screens: Rodzina, Powiadomienia, Konto, Prywatność, Aplikacja + wspólny olive header chrome. |
| `lib/features/settings/widgets/**` | Restyle tiles/switch (kwadratowy track 44×26, olive); children section styling; **bez** zmiany logiki DeleteAccountSheet / invite / children handlers. |
| `lib/screens/settings/privacy_consents_section.dart` | Styling; ukryć „Ustawienia cookies” na iOS/Android (`!kIsWeb`); zostawić na web. |

### 3b) Bug fix (jedyna zmiana provider)

| Path | Scope |
|---|---|
| `lib/providers/app_provider.dart` | **Tylko** load/save `notifyMessages` per userId w SharedPreferences (wzór PIN/`_preferences`); `setNotifyMessages` async-persist. **Nie** ruszać `notifyCalendar` / `notifySwaps` / `notifyFinance` (pola zostają). |

### 3c) l10n / tests / docs

| Path | Scope |
|---|---|
| `lib/l10n/en_overlay.dart` | Nowe stringi PL→EN (grupy, summary lines, „← Ustawienia”, „Język i kraj”, itd.) |
| `test/goldens/stage_6b/**` (+ runner) | Main + 5 grup @ 360/390/430 + textScale 1.3/2.0; demo/test family only |
| `test/settings_*` / `test/stage_6b_*` (new or update smoke) | Focus parentInvite/addChild; logout dialog; delete needs password; HC → provider; consents load/save; notifyMessages survives reload; EN overlay |
| `docs/rebrand/impact-stage-6b.md` | Ten raport + raw summaries po Turn B |
| `docs/rebrand/screens/stage-6b/**` | BEFORE/AFTER screenshots (po GO) |
| `integration_test/screenshots_test.dart` | **Tylko jeśli** Kinga YES w pyt. 9 |

### 3d) Opcjonalnie po odpowiedzi Kingi

| Path | Kiedy |
|---|---|
| `pubspec.yaml` / `pubspec.lock` | Tylko jeśli YES na `package_info_plus` (pyt. 3) |
| Wire PIN / recovery w Konto | Tylko jeśli YES w pyt. 1–2 (nadal w `settings` / `sections`, sheet’y już istnieją) |

### 3e) Wykluczone

- `lib/data/**` (persist bez nowego store — pyt. 8)
- models, serializers, backend, auth flows
- consent text/storage/versioning
- logika `DeleteAccountSheet` / invite code
- paywall / Stripe / C11
- `web/**`, `netlify.toml`, `main`
- zmiana zachowania `SettingsFocus` poza scroll/open we właściwym miejscu

**Poza listą = violation.**

---

## 4) Symbole / usages (LIVE)

### 4a) Nawigacja / focus

| Symbol | Usages |
|---|---|
| `SettingsScreen` / `SettingsFocus` | `settings_screen.dart` (def); `dashboard_home.dart` (push); `onboarding_tour_card.dart` (`parentInvite`); test smoke + `onboarding_tour_parent_invite_test` (string `SettingsFocus.addChild`) |
| `_parentInviteKey` / `_addChildKey` / `_applyFocusIfNeeded` | tylko `settings_screen.dart` — Turn B: przenieść na ekran Rodzina, focus musi nadal działać |
| `canShowInviteCode` | `settings_screen.dart` — warunek: inviteCode nonempty + parentA/B |

### 4b) Powiadomienia — grep Turn A (wklejka)

```
notifyCalendar / notifySwaps / notifyFinance — READERS poza settings UI: BRAK
notifyMessages — READERS:
  lib/main.dart (push notifyEnabled)
  lib/features/messaging/messaging_screen.dart
  lib/features/calendar/calendar_screen.dart
  lib/widgets/custody_schedule_wizard.dart
```

Pełny grep (dart):

- `setNotifyCalendar` / `setNotifySwaps` / `setNotifyFinance` — tylko `settings_screen.dart` + definicje w `app_provider.dart`
- `notifyCalendar` / `notifySwaps` / `notifyFinance` getters — tylko settings UI + provider fields
- **Wniosek:** wiersze UI do usunięcia; pola providera **zostają** (zgodnie ze stage)

`notifyMessages` dziś: `setNotifyMessages` tylko `notifyListeners()` — **bez** SharedPreferences → reset do `true` po restarcie (bug 4b).

`toggleHighConflictMode` — zostaje; ten sam error snackbar.

### 4c) Usuwane placeholdery

| Symbol | Status |
|---|---|
| `_showPreLaunchPlaceholderSections` (= `false`) | cała gałąź + `_showBillingHistory` / `_showCancelDialog` / `_showFeatureInfo` (tylko pod placeholdery) → **usunąć** |
| Fake „39,99” / „15 maja 2025” / Metoda płatności | dead code behind flag |

### 4d) PIN / recovery (pytania 1–2)

| Symbol | Call sites z UI Settings |
|---|---|
| `runGenerateRecoveryCodeFlow` | **0** (tylko własny plik) |
| `SetupPinSheet` / `ChangePinSheet` | **0** poza własnymi plikami |
| `PinLockStore` / overlay | działa w `main` / provider; **brak wejścia z Settings** |

`test/parent_family_role_test.dart` dziś asercjuje `settings_screen` **nie** zawiera `generate_recovery_code_flow` — jeśli YES na kod odzyskiwania, asercję trzeba zaktualizować (lista w PR).

### 4e) Wersja

- Hard-code: `'1.0.0 (MVP)'`, footer `Coparentes v1.0.0`
- `package_info_plus`: **brak** w dependencies
- Bez nowej zależności: nie ma w kodzie innego źródła build number

### 4f) Country profile — odpowiedź z kodu (pytanie stage „list from code”)

`AppProvider.setCountryProfile` (komentarz w kodzie): *„Country changes currency and profile only. It does not switch the UI language.”*

Co robi wybór kraju **w praktyce**:

1. Ustawia `_countryProfile` (`CountryProfiles.byCode`) — **tylko w pamięci** (brak zapisu do prefs; po restarcie wraca PL).
2. Zmienia `currencyCode` używany w UI finansów (`expense_card`, `add_expense_sheet`, `finance_snapshot_card`, summary/category bars, itd.).
3. **Nie** wywołuje `setLocale` — język UI to osobny `setLocale` / `LocaleStore`.
4. `profile.languageCode` / `localeCode` / `supportedLanguages` w pickerze to tylko podtytuł listy; **nie** są aplikowane przy tapnięciu.
5. Wyjątek demo: gdy demo + język `en`, `currencyCode` getter forsować `EUR` niezależnie od profilu.

**Poza językiem i walutą:** w kodzie nie ma innych skutków (brak zmian formatu dat, legal, API locale, custody, itd.).

### 4g) Legal / cookies / RODO

| Item | Kod |
|---|---|
| `LegalConfig.websiteUrl` | `AppEnvironment.publicSiteUrl` — fallback **`https://getcoparentes.app`** (nie pusty) |
| `privacyUrl` / `termsUrl` | pochodne od websiteUrl — wiersz „Regulamin…” **można pokazać** |
| Cookies button | `CookieConsentController.openSettings()` w `privacy_consents_section.dart` — ukryć gdy `!kIsWeb` |
| RODO mailto | istniejący `_showRodoExportDialog` → `LegalConfig.supportEmail` |
| Pomoc | mailto / istniejący helper support |

### 4h) Widgets do restyle (ALLOWED)

`SwitchTile`, `InfoTile`, `ActionTile`, `SettingsDivider`, `SectionHeader`, `SettingsCard`, `ChildrenSettingsSection`, `IosSettingsAccordion` (prawdopodobnie nieużywany po regroup — zostawić plik lub uprościć bez łamania importów).

Switche: square 44×26, border olive 1.5, knob square; ON = olive fill (**nie** `BrandTokens.action` / dawne terracotta).

---

## 5) Web impact

- Praca tylko na `rebrand/stage-6b` → PR do `rebrand/integration`.
- **Nic nie idzie na `main` / Netlify** w tym stage.
- Cookies: ukrycie na mobile; na web (`kIsWeb`) zostaje — web produkcyjny i tak z `main`, nie z tej gałęzi.
- Wspólny `settings_screen.dart`: po merge do integration web-preview na rebrand zobaczy nowy layout Settings (to zamierzone na branchu rebrand). **Nie** zmieniamy `web/**`.

Pytanie (nie implementować bez odpowiedzi): czy po przyszłym SYNC web ma dostać ten sam Settings, czy kiedyś feature-flag mobile-only? Dziś stage = app regroup na rebrand branch.

---

## 6) Dependent tabs / features

| Area | Impact |
|---|---|
| Start | Avatar → Settings push; bez bottom tabs na Settings; **nie** kopiować headera Start |
| Czat / Kalendarz | Czytają `notifyMessages` + HC — po persist zachowanie stabilniejsze |
| Finanse | Currency row znika z Settings; waluta nadal z country profile |
| Dokumenty / Eksport | brak |
| Dziecko login | brak (parent settings only) |
| Ustawienia appearance | już ukryte (C7/C8) — bez zmian |
| Login / register / onboarding / recovery | recovery entry tylko jeśli YES pyt. 1; tour invite focus musi działać |
| Demo / seed | goldeny na demo |
| Offline sync | brak |
| E2E encryption | recovery code entry = opcjonalne YES |
| Push | `notifyMessages` gate w `main.dart` |
| English overlay | nowe klucze |
| Analytics | brak zmian nazw eventów |

---

## 7) Risk level

**MEDIUM (ŚREDNIE)**

- Nie HIGH: bez modeli/API/DB/auth contract/consent versioning/payments.
- MEDIUM bo: duża przebudowa nawigacji Settings + krytyczny `SettingsFocus` + lokalny persist w providerze + wiele goldenów.

---

## 8) Tests — pokrycie i luki

### Istniejące

| Test | Relacja do 6b |
|---|---|
| `test/settings_screen_smoke_test.dart` | Accordion „Profil/Przestrzeń/…” — **do przepisania** pod grupy |
| `test/onboarding_tour_parent_invite_test.dart` | string `SettingsFocus.addChild` |
| `test/parent_family_role_test.dart` | source assert bez recovery flow |
| `test/generate_recovery_code_test.dart` | flow unit — bez UI Settings |
| Consent / cookie tests | consents nadal; cookies UI mobile hide |

### Do dodania (stage)

- Golden variants: main + Rodzina + Powiadomienia + Konto + Prywatność + Aplikacja @ 360/390/430 + textScale 1.3/2.0
- Widget: `SettingsFocus.parentInvite` / `.addChild` lądują na invite / add child
- Logout dialog; delete account requires password; HC calls provider; consents load/save
- Unit: `notifyMessages` survives provider reload
- EN overlay keys for new strings

### Baseline failures (nie naprawiać po cichu)

Patrz §9 — 4 faili pre-existing.

---

## 9) Baseline (raw)

### `flutter analyze`

```
249 issues found. (ran in 3.3s)
```

(Pre-existing infos/warnings; brak nowego gate „0 issues” historycznie na tym branchu — Turn B: **0 new** relative to this baseline.)

### `flutter test`

```
00:18 +406 -4: Some tests failed.

Failing tests:
  test/goldens/stage_5a_finance_decision_test.dart: … overview 430@1.0
  test/goldens/stage_5b_split_selector_test.dart: add sheet 390@2.0
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
```

Raw snippets:

```
Expected: <2>
  Actual: <null>
(recovery_code_onboarding_test)

Expected: true
  Actual: <false>
(cookie_consent_controller_test — first visit shows collapsed banner)
```

**Backend `npm test`:** NOT RUN (backend nietknięty).

---

## 10) Open questions / notes for Turn B

- Header nie może wyglądać jak Start (zakaz mint/terracotta header, numbered colour tags, bottom tabs) — olive/ink solid + Hanken title (nie Newsreader hero).
- „Usuń konto” przenosi się z accordion Konto na main (text link `BrandTokens.action`) — flow `DeleteAccountSheet` bez zmian logiki.
- `IosSettingsAccordion` może zostać martwy po regroup — nie usuwać z dysku bez potrzeby; po prostu nie używać na main.
- Dark theme forced off (TD5/C8) — restyle na `BrandTokens.paper` / olive, nie rozbudowywać `isDark` branches.
- F3 Stripe / paywall **poza** planem (zostaje na `feature/f3-stripe`).

---

## 11) Turn B checklist (po GO)

1. Tag `pre-stage-6b` na head `rebrand/integration` przed prośbą o merge.
2. Branch `rebrand/stage-6b`.
3. Tylko ALLOWED LIST (+ opcjonalne ścieżki po YES).
4. `flutter analyze` / `flutter test`; update-goldens tylko stage_6b.
5. Screenshots BEFORE/AFTER → `docs/rebrand/screens/stage-6b/`.
6. PR → `rebrand/integration`; merge dopiero po `MERGE OK`.

---

## 12) Turn B — wykonane (1 Dec 2026)

- Branch: `rebrand/stage-6b`
- Tag lokalny: `pre-stage-6b` → `3837f78` (`origin/rebrand/integration`) — **nie pushnięty** (czekam na polecenie)
- UI: main 5 grup + 5 sub-ekranów; olive header; Kod odzyskiwania TAK; PIN NIE
- `notifyMessages` persist per userId w `AppProvider` / SharedPreferences
- `package_info_plus` + real version footer
- Cookies row ukryty gdy `!kIsWeb`
- Goldeny: `test/goldens/stage_6b/` (30 PNG)
- Widget/unit: `test/stage_6b_settings_test.dart` + smoke
- Screenshots iOS: **NOT RUN** (brak sesji symulatora); skrypt `integration_test/screenshots_test.dart` rozszerzony; notatka w `docs/rebrand/screens/stage-6b/README.md`

### Raw summaries (po Turn B)

`flutter analyze`:
```
248 issues found. (ran in 5.6s)
```
(Baseline Turn A: 249 — brak nowych regresji z naszego diffu.)

`flutter test`:
```
00:20 +443 -4: Some tests failed.
```
Te same 4 pre-existing: stage_5a golden, stage_5b golden, recovery_code_onboarding, cookie_consent_controller.

Stage 6b targeted: **All tests passed** (widget + 30 goldens).
