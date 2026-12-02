# Stage 6 — Impact report (Turn A + Turn B)

**Turn:** B coded on `rebrand/stage-6` (from `origin/rebrand/integration` @ `5e4dc63…`)  
**Date:** 30 Nov 2026  
**Backend:** **brak** (C4 visual only; C11 paywall out of plan).  
**REVIEW GATE (C12):** **NIE**

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** login / rejestracja / zaproszenie / zgody / OTP / reset hasła wyglądają jak brand (krem, terracotta, Newsreader/Hanken, logo poziome, kwadratowe karty) — **bez** zmiany kroków, walidacji ani logiki.
2. **Ryzyko:** **ŚREDNIE** (duży plik `role_selection_screen.dart` + wiele ekranów auth; wspólny kod web/mobile na branchu rebrand; bez API/DB/auth contract).
3. **Co mogłoby się zepsuć:** tap targets / czytelność karty logowania; regresja testów consent/invite (teksty, `Key`); baseline już ma fail `recovery_code_onboarding_test` (poza Stage 6 nie naprawiamy po cichu).
4. **Zapobieganie:** tylko ALLOWED LIST + styling w `build`; zero zmian kroków / demo link / consent content; goldeny auth; lista „keep green” bez zmiany asercji logiki.
5. **Pytania do Kingi — ODPOWIEDZI (30 Nov 2026):**
   1. **Copy:** **A TAK** — `Dołączanie` → `Zaproszenie`. Reszta copy pod mock-up: **B TAK** (`Jestem`), **C TAK** (`Mamą`/`Tatą`). D/E nadal **ZAKAZ**.
   2. **Tab:** **`Zaproszenie`** (nie „Dołączanie”); share/SMS body też spójnie „Zaproszenie”.
   3. **Paywall / Subscription:** **WYKLUCZONE** (C11) — OK.
   4. **`child_onboarding_sheet`:** **POZA** Stage 6 (nie ma go w flow-konto mock-up; Ustawienia/tour).
   5. **ALLOWED LIST rozszerzenie:** **TAK** (consent panel + invite sheets + opcjonalnie chrome + `en_overlay` dla A/B/C + impact/goldeny/testy).
   6. **Baseline recovery/cookie fail:** **zostają** — nie naprawiamy w 6.
   7. **Web + mobile w `role_selection_screen`:** **TAK** (oba, tylko rebrand branch).
   8. **Goldeny stage_6:** **TAK**.
   - Consent tiles: layout **jak mock-up** (Akceptuj wszystkie full-width; Odrzuć + Ustawienia w rzędzie).
   - `login_button_label_fit_test`: przepisać na **Hanken** (nie DMSans).

---

## 1) Git gate

- `git fetch`: OK
- Working tree: **czyste** (`git status --porcelain` puste)
- Current branch: `rebrand/integration`

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `5e4dc63aad451ec41a86c3160cc597be5a301ea1` | 2026-11-30 00:39:23 +0100 | Merge pull request #22 from …/rebrand/stage-5f |
| `origin/mobile/main` (mobile release) | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 from …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam commit co `mobile/main`) |

Divergence:
- `origin/rebrand/integration..origin/main` => **0**
- `origin/rebrand/integration..origin/mobile/main` => **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Backend: Stage 6 **nie** rusza backendu. Railway auto-deploy przy merge backend `main`: **nie dotyczy** (brak PR backend).  
Turn B utworzy **`rebrand/stage-6`** from `origin/rebrand/integration`.

---

## 2) ALLOWED LIST (Turn B) — propozycja

Tylko te ścieżki wolno tworzyć/zmieniać (po GO + odpowiedziach):

### 2a) Auth screens — **tylko** `build` / private UI widgets (kolory, fonty, spacing, radius, logo, button/input styles). **Bez** zmian logiki submit/nawigacji/walidacji/mode machine.

| Path | Scope |
|---|---|
| `lib/screens/auth/role_selection_screen.dart` | Główny shell: backdrop krem zamiast niebieskiego gradientu; `BrandText` zamiast `_loginPoppins`/`_loginInter` (dziś DMSans); CTA terracotta zamiast `_demoOrange` / `_tabBlue` / `_loginGreen`; `BrandLogo` / `logo_poziome`; większa karta; radius 0; taby/chipy/inputy per guidelines. Demo horse **zostaje** (link + route bez zmian). |
| `lib/screens/auth/consent_registration_screen.dart` | Shell mobile/web: tło, typografia tytułów, karty radius 0, przyciski z `MobileOnboarding`/`BrandTokens`. Keys (`consent_create_button`), teksty zgód, submit flow — bez zmian. |
| `lib/screens/auth/invite_partner_screen.dart` | Styl: typografia, dashed box (via chrome), przyciski. Logika copy/send/continue — bez zmian. |
| `lib/screens/auth/post_register_add_child_screen.dart` | Styl formularza / przycisków / skip link. |
| `lib/screens/auth/join_parent_flow_screen.dart` | Styl kroków 0/1/2 UI (etykiety „Krok X z 2” **zostają**). |
| `lib/screens/auth/otp_verification_screen.dart` | Styl OTP (pola, przyciski, błędy wizualne). |
| `lib/screens/auth/reset_password_screen.dart` | Styl formularza. |
| `lib/screens/auth/must_change_password_screen.dart` | Styl gate. |
| `lib/screens/auth/unsupported_role_screen.dart` | Styl komunikatu. |

### 2b) Invite / consent widgets (pyt. 5 — poza `auth/**`, ale Stage 6 je wymienia)

| Path | Scope |
|---|---|
| `lib/widgets/registration_consent_panel.dart` | Styl tile’y / checkboxów / borderów (dziś `MobileOnboarding.blue` + `Color(0xFFD7DEE8)`). **Wszystkie** checkboxy zostają widoczne. Treści z `ConsentConfig` — **nie ruszamy**. |
| `lib/features/settings/widgets/email_invite_sheet.dart` | Styl only. |
| `lib/features/settings/widgets/parent_invite_actions_sheet.dart` | Styl only (radius 0, brand paper/action). Keys `parent_invite_*` bez zmian. |
| `lib/widgets/mobile_onboarding_chrome.dart` | **Opcjonalnie** drobny polish typografii / dashed box (kolory już = `BrandTokens` po 1b). Bez zmiany tekstów trial info. |

### 2c) Tests / docs / l10n

| Path | Scope |
|---|---|
| `test/goldens/stage_6/**` (+ manifest/test runner jak w 1b–5f) | Nowe goldeny ekranów z listy |
| `test/login_button_label_fit_test.dart` | **Tylko jeśli** fonty login przejdą na Hanken — dopasować pomiar do nowego fontu (nie zmieniać etykiet logiki). Lista asercji w PR. |
| `lib/l10n/en_overlay.dart` | **Tylko** jeśli Kinga zatwierdzi copy w §5 |
| `docs/rebrand/impact-stage-6.md` | Ten raport + raw summaries po Turn B |

### 2d) Wykluczone (nawet jeśli w `auth/**`)

| Path | Powód |
|---|---|
| `lib/screens/auth/auth_home_resolver.dart` | Brak UI (routing) |
| `lib/screens/auth/paywall_screen.dart` | C11 — poza planem (pyt. 3) |
| `lib/screens/auth/subscription_screen.dart` | C11 |
| `lib/screens/auth/child_onboarding_sheet.dart` | Pyt. 4 — domyślnie **poza** Stage 6 |
| `lib/config/consent_config.dart` | Consent text/versioning — zakaz |
| `lib/providers/**`, serializers, backend, `web/**`, `netlify.toml`, `main` | Zakaz |

**Poza listą = violation.**

---

## 3) Ekrany LIVE + stringi (co „dotykamy”)

Źródło inventory §8: entry = `role_selection_screen.dart`; `_AuthMode` = `login | register | join | joinChild`; `_Audience` = `adult | child`.

### 3a) Mapa ekranów vs mock-up (STYLE only)

| Mock-up panel | LIVE dziś | Stage 6 |
|---|---|---|
| Powitanie (Logowanie / Rejestracja / Zaproszenie) | `RoleSelectionScreen` — taby Logowanie / Rejestracja / **Dołączanie** + Dorosły/Dziecko | Restyle; **nie** zmieniamy liczby/kolejności trybów; tab name = pyt. 2 |
| O Tobie | Ten sam screen, mode register + `OnboardingProgressHeader` „Krok 1 z 2” | Restyle; **nie** „Krok 1 z 4” |
| Zgody | `ConsentRegistrationScreen` + `RegistrationConsentPanel` („Krok 2 z 2”) | Restyle; 6 checkboxów zostaje |
| Zaproś | `InvitePartnerScreen` | Restyle |
| Dodaj dziecko | `PostRegisterAddChildScreen` | Restyle |
| Start z przypomnieniem | **poza** Stage 6 (już Stage 2 Start) | Nie ruszamy |
| (Join flow) | `JoinParentFlowScreen` | Restyle |
| OTP | `OtpVerificationScreen` | Restyle |
| Reset / must-change password | `ResetPasswordScreen` / `MustChangePasswordScreen` | Restyle |

Mock-up `flow-konto-F-v3-3.png` = **tylko** kolory / type / spacing (C4 + Stage prompt).

### 3b) Symbole UI do zmiany + usages (LIVE)

| Symbol | Plik | Usages | Zmiana 6 |
|---|---|---|---|
| `_loginPoppins` / `_loginInter` | `role_selection_screen.dart` | tylko ten plik | → `BrandText` (Hanken/Newsreader); usunąć aliasy DMSans |
| `_demoOrange` / `_demoOrangeHover` | tenże | `_DemoLaunchButton`, primary hover paths | → `BrandTokens.action` (demo **przycisk** styl; link zostaje) |
| `_loginGreen` / `_tabBlue` | tenże | chips / tabs | → `olive` / `action` / `hair` |
| `_LoginMarketingBackdrop` / `_LoginOrb` | tenże | Scaffold body | → flat `BrandTokens.bg` (bez blue gradient / orbs) **lub** BrandBackdrop |
| `_LoginPrimaryButton` | tenże | CTA | terracotta `action` / `actionFg`, radius 0 |
| `_ModeSelector` / `_RoleChoiceChip` | tenże | taby + Dorosły/Dziecko | brand underline / olive selected; radius 0 |
| `_Field` | tenże | TextFields | paper + olive border, radius 0 |
| `_BrandIntroCard` logo asset | tenże | white wordmark | → `BrandLogo` / `logo_poziome` (ciemny ink na kremie) |
| `BrandCard` borderRadius: 24 | call in role_selection | 1 | → `BrandTokens.radius` (0) + większy padding |
| `MobileOnboarding.*` | już BrandTokens | consent/invite/join/add-child | ewentualny polish typografii |
| `RegistrationConsentPanel` / `_ConsentTile` | `registration_consent_panel.dart` | consent + join flow | styl tile/checkbox |
| `OnboardingDashedCodeBox` | `mobile_onboarding_chrome.dart` | invite | styl only |
| `ParentInviteActionsSheet` / `EmailInviteSheet` | settings/widgets | Settings + tour | radius/kolory |

**Nie zmieniamy (zakaz Stage 6):**  
`_AuthMode`, `_Audience`, submit/validation, `registerWorkspace`, OTP verify, password rules, `ConsentType` / `ConsentConfig` titles/descriptions/versioning, invite-code generation/copy logic, analytics (`login` / `sign_up` / `demo_enter`), route names, widget `Key`s (`consent_create_button`, `parent_invite_copy`, `parent_invite_send_email`, `email_invite_copy_code`), demo horse → demo enter route.

### 3c) Stringi widoczne — lista „touch” (render / `context.tr`)

**Styl only (string zostaje ten sam, chyba że §5 OK):**

**RoleSelectionScreen:**  
`Dorosły`, `Dziecko`, `Logowanie`, `Rejestracja`, `Dołączanie`, `Login`, `Imię użyte przy pierwszym dołączeniu`, `Data urodzenia`, `Wybierz datę (DD-MM-RRRR)`, `Hasło`, `Minimum 8 znaków`, `E-mail` / hint `twoj@email.pl`, `Hasło lub 12 cyfr z maila`, `Nie pamiętam hasła`, `Krok 1 z 2`, `O Tobie`, `Imię`, `Nazwisko`, `Mama`, `Tata`, `Nazwa przestrzeni`, `Kod zaproszenia do przestrzeni`, `Imię i nazwisko`, `Kod zaproszenia dziecka`, `Sprawdź kod`, `Podaj datę urodzenia…`, `Login (imię przy pierwszym dołączeniu)`, `Zaloguj`, `Dalej`, `Zarejestruj`, `Dołącz`, `Wejdź`, `Spokojne rodzicielstwo po rozstaniu`, feature bullets (`Komunikacja` / `Organizacja` / `Finanse` + subtitles), `Tryb demo — …`, `Tryb demo`, `Wybierz tryb wersji demo`, `Anna — matka`, `Marek — ojciec`, `Franek — dziecko`, `Ustawienia cookies`, `Pokaż hasło` / `Ukryj hasło`, `To może potrwać chwilę...`, forgot-password dialog strings, błędy walidacji (snackbary — bez zmiany treści).

**ConsentRegistrationScreen + panel:**  
`Krok 2 z 2`, `Zgody`, `Akceptuj wszystkie`, `Odrzuć opcjonalne`, `Ustawienia zgód`, `Załóż konto` / web `Utwórz`, `Zaznacz wymagane zgody`, `Wymagane` / `Opcjonalne`, `Czytaj więcej`, tytuły/opisy z `ConsentConfig` (**nie edytujemy**), trial box text z `OnboardingInfoBox.trial`.

**InvitePartnerScreen:**  
`Zaproś drugiego rodzica`, body o wspólnym kalendarzu, `Kopiuj kod`, `Wyślij`, `Zrobię to później` / `Gotowe`, snackbary, body share (zawiera słowo „Dołączanie” — pyt. 2).

**PostRegisterAddChildScreen:**  
`Dodaj dziecko`, helper, `Imię i nazwisko dziecka`, `Data urodzenia`, `Wybierz datę`, `+ Dodaj więcej…` / ukryj, `Szkoła`, kody dziecka, `Kopiuj`, `Zrobię to później`, `Dalej`.

**JoinParentFlowScreen:**  
`Krok 1 z 2` / `Krok 2 z 2`, `Wpisz kod`, helpers, `Dalej`, `Dołącz do przestrzeni`, `Zaczynamy`, zgody (panel), pola imię/email/hasło.

**OTP / Reset / Must-change / Unsupported:**  
istniejące stringi ekranu (Weryfikacja, Potwierdź, zaufaj urządzeniu, Ustaw nowe hasło, itd.) — styl only.

### 3d) Propozycje copy (tylko po GO pyt. 1) — old → new

| # | Old | New | Status |
|---|---|---|---|
| A | `Dołączanie` (tab + share „Dołączanie”) | `Zaproszenie` | **ZATWIERDZONE** Kinga |
| B | (brak) | `Jestem` nad Mama/Tata | **ZATWIERDZONE** (mock-up, „reszta jak uważasz”) |
| C | `Mama` / `Tata` | `Mamą` / `Tatą` | **ZATWIERDZONE** (mock-up) |
| D | `Krok 1 z 2` / `Krok 2 z 2` | `Krok X z 4` | **ZAKAZ** — struktura kroków |
| E | Usunąć link demo | — | **ZAKAZ** Stage 6 |

**Consent checkbox labels / legal copy:** **zero** zmian (zakaz).  
`en_overlay`: dodać EN dla A/B/C (`Invitation` / `I am` / `Mum`/`Dad` forms as needed).

---

## 4) Web impact

- Praca wyłącznie na `rebrand/stage-6` → PR do `rebrand/integration`. **Nic nie idzie na `main` / Netlify.**
- `role_selection_screen.dart` jest **współdzielony** (web + mobile). Restyle zmieni wygląd logowania także w buildach mobile-branch web preview — **nie** w produkcji Netlify (`main`).
- C1 / C18: web produkcyjny bez zmian; późniejsza adopcja rebrandu = osobny plan.
- Pytanie (pyt. 7): czy restylujemy też desktop 2-kolumnowy layout w tym pliku (tak — proponowane).

Backend / Railway: **nie dotyczy**.

---

## 5) Dependent tabs / features

| Obszar | Impact Stage 6 |
|---|---|
| Start | Brak (poza ewentualnym banerem invite już zrestylowanym w Stage 2) |
| Czat / Kalendarz / Finanse / Dokumenty | Brak |
| Dziecko (child login) | Tylko styl ścieżki login child w `RoleSelectionScreen` / joinChild — logika bez zmian |
| Ustawienia | Invite sheets styl (jeśli na liście); appearance bez zmian |
| Login / registration / onboarding / recovery | **Tak — wizualnie**; logika / recovery timing **nie** |
| Demo mode & seed | Link i route **zostają**; kolor przycisku demo → brand action |
| Offline sync | Banner na login — tylko spacing/padding wokół |
| E2E encryption | Brak |
| Push | Brak |
| English overlay | Tylko jeśli copy §5 |
| Analytics | Nazwy eventów bez zmian |
| Paywall | Wykluczone (C11) |

---

## 6) Risk level

**MEDIUM** (plan Stage 6 = medium; presentation-only across many screens; shared auth shell).

Nie HIGH: brak models/serializers/API/DB/auth contract/encryption/consent versioning/payments/onboarding state machine.

Podbicie do HIGH tylko jeśli Turn B naruszy kroki, consent storage, OTP lub recovery — **nie planujemy**.

---

## 7) Tests

### Keep green (Stage 6 prompt) — asercje logiki **bez zmian**

| Test | Baseline Turn A |
|---|---|
| `test/consent_registration_screen_test.dart` | **PASS** |
| `test/consent_logic_test.dart` | **PASS** (w suite) |
| `test/email_invite_test.dart` | **PASS** |
| `test/onboarding_tour_parent_invite_test.dart` | **PASS** |
| `test/parent_invite_actions_test.dart` | **PASS** |
| `test/recovery_code_*.dart` / `generate_recovery_code_test.dart` | `generate_recovery_code_test` **PASS**; `recovery_code_onboarding_test` **FAIL pre-existing** (pyt. 6) |

### Related

| Test | Uwaga |
|---|---|
| `test/login_button_label_fit_test.dart` | Mierzy DMSans — po zmianie fontów login może wymagać update (lista w PR) |
| Goldeny Stage 6 | Nowe (pyt. 8) |

### Gaps Turn B wypełni

- Goldeny stage_6 dla ekranów z ALLOWED LIST (warianty szerokości / textScale per protocol).
- Po Turn B: `flutter analyze` (0 new) + `flutter test`; lista zmienionych asercji w PR (tylko visual/font fit).

---

## 8) Baseline (raw)

### `flutter analyze`

```
258 issues found. (ran in 7.7s)
```

(Pre-existing info/warning; Turn B: 0 **new** issues.)

### `flutter test`

```
00:16 +349 -2: Some tests failed.

Failing tests:
  test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
    Expected: <2>
      Actual: <null>
  test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner
    Expected: true
      Actual: <false>
```

**Pre-existing — nie naprawiamy w Stage 6** (pyt. 6).

Backend `npm test`: **NOT RUN** (backend nietknięty).

---

## 9) Beyond styling? — STOP check

| Kandydat | Poza stylingiem? | Decyzja Turn A |
|---|---|---|
| Tokeny / fonty / logo / spacing / większa karta / radius 0 | Nie | **GO path** |
| Tab Dołączanie → Zaproszenie | Copy only | Pyt. 1–2; default **nie** |
| Krok X z 4 / usunięcie demo | Tak (struktura / zakaz) | **STOP — nie robimy** |
| Zmiana consent text / OTP / recovery | Tak | **STOP — nie robimy** |
| Paywall restyle | Poza C11 | Wykluczone (pyt. 3) |

**Wniosek:** Stage 6 da się domknąć **wyłącznie** stylowaniem. REVIEW GATE (C12) **nie** jest wymagany, o ile Turn B nie wyjdzie poza ALLOWED LIST / nie ruszy logiki.

---

## 10) Kinga simulator check (po Turn B / merge)

1. Zarejestrować świeże fake konto end-to-end (zgody → invite → add child / skip).
2. Wylogować i zalogować ponownie (OTP jeśli włączone na env).
3. Smoke: join kodem (tab Dołączanie) + child join path.
4. Demo horse nadal otwiera demo.

---

## 11) Open questions (reszta)

- Layout consent: dziś 3 tile’y w jednym rzędzie; mock-up ma „Akceptuj wszystkie” full-width + 2 secondary — **tylko layout**, checkboxy wszystkie widoczne. Czy preferujesz layout mock-upu, czy zostawić 3-kolumnowy rząd (styl kolorów)?
- Czy `login_button_label_fit_test` ma zostać przepisany na Hanken, czy usunąć pomiar DMSans i oprzeć się na goldenach? (Preferuję: przepisać na Hanken + zostawić test.)


---

## 12) Turn B — raw summaries (30 Nov 2026)

### `flutter analyze`
```
258 issues found. (ran in 3.5s)
```
**0 new** vs Turn A baseline (258). Stage 6 files: no warnings.

### `flutter test`
```
+362 -2 (same pre-existing fails as Turn A)
Failing (pre-existing, not fixed):
  recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2
  cookie_consent_controller_test.dart: first visit shows collapsed banner
```
Keep-green Stage 6: consent_registration / consent_logic / email_invite / onboarding_tour_parent_invite / parent_invite_actions / generate_recovery_code / login_button_label_fit / stage_6 goldens — **PASS**.

### Goldens
Updated/created under `test/goldens/stage_6/` via `--update-goldens` (login + consent panel; 360/390/430 × textScale 1.0/1.3 + login 390@2.0).

### Screenshots (`integration_test/screenshots_test.dart` iPhone 15)
**NOT RUN** — Turn B lokalnie bez Device Hub / sim run w tej sesji. Kinga: rejestracja fake + login (simulator check z promptu Stage 6).

### Changed assertions (for PR)
- `test/login_button_label_fit_test.dart`: DMSans → HankenGrotesk; tab `Dołączanie` → `Zaproszenie` / EN `Invitation`; card padding 20/40.
- New: `test/goldens/stage_6_auth_shell_test.dart` + PNGs + manifest.

### Copy shipped (approved)
- Tab + share: Zaproszenie
- Jestem + Mamą / Tatą
