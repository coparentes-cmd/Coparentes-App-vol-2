# Stage R2 — Impact report (Turn A + Turn B)

**Turn:** B — coding after `GO` (1 Dec 2026: „odzyskiwanie skip, reszta go”)  
**Date:** 1 Dec 2026  
**Branch:** `rebrand/stage-r2` from `origin/rebrand/integration` @ `85c5de9`  
**Backend:** **brak PR** (paint only; payments / `/billing/*` / Stripe flow untouched)  
**REVIEW GATE (C12):** **NIE**  
**Prerequisite:** Stage R1 zmergowany — **OK** (`Merge pull request #35 …/rebrand/stage-r1`)

### DECISIONS FROM KINGA (1 Dec 2026 — locked)

1. **PAINT ONLY.** Stripe Checkout / Customer Portal w przeglądarce (`createCheckoutUrl`, `createPortalUrl`, `openExternalUrl`), billing status, trial, `resolveAuthenticatedHome` / `enforceMobilePaywall`, `/billing/*` — **bez zmian**.  
2. **Apple IAP** = osobny późniejszy projekt. W R2 tylko **lista** (poniżej) pod guideline 3.1.1 — **nie** implementujemy.  
3. **Chat E2E retired** (`c1164f9`): `e2e_unlock_sheet.dart` = dead — **nie** restylować. PIN lock — **nie** ruszać.

### GO decisions (Kinga, 1 Dec 2026)

1. **Kod odzyskiwania:** **SKIP** — nie restylować; orphaned UI po E2E (cleanup poza R2).  
2. **Paywall goldens:** locked + trial **banner** + subscription active (brak osobnego „paywall trial”).  
3. **Newsreader:** **nie** — headline paywallu = `BrandText.l`.  
4. **Screenshot harness:** TAK — `Navigator.push` Paywall/Subscription w demo; banner tylko goldeny.  
5. **Copy:** bez zmian.

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** Paywall (koniec trialu), ekran Subskrypcja i banner „kończy się trial” dostają wygląd Teal v2.0 jak login/Ustawienia (kwadraty, tokeny, logo Stage 6). Płatności działają tak jak dziś (Stripe w przeglądarce).
2. **Ryzyko:** **NISKIE** — tylko styling w build / kolory / typografia; zero providerów, API, billing, pubspec.
3. **Co mogłoby się zepsuć:** tap targets przycisków paywall; przypadkowa zmiana handlerów Checkout/Portal; banner niewidoczny w demo (dziś celowo ukryty).
4. **Zapobieganie:** ALLOWED LIST + paint-only; widget test „przyciski wołają te same metody providera (mock)”; keep-green istniejące billing/recovery testy; goldeny tylko R2.
5. **Decyzje Kingi zapisane (§ GO powyżej).** Recovery SKIP; reszta paint.

**Railway / backend:** Stage R2 **nie** rusza backendu. Merge backend `main` = auto-deploy (fakt z `docs/rebrand/release-backend.md`) — **nie dotyczy**.

---

## 1) Git gate

- `git fetch`: OK  
- Working tree: **czyste**  
- Current branch at analysis: `rebrand/integration` (up to date with origin)

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `85c5de975ae0770a40087878db763f89eb96ad03` | 2026-12-01 22:14:20 +0100 | Merge pull request #35 …/rebrand/stage-r1 |
| `origin/mobile/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge pull request #7 …/feature/f2b-on-f3 |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | (ten sam tip co mobile/main) |

Divergence:
- `rebrand/integration..origin/main` → **0**
- `rebrand/integration..origin/mobile/main` → **0**

**SYNC nie wymagany.** Gate Turn A: **OK**.

Turn B utworzy **`rebrand/stage-r2`** z `origin/rebrand/integration` po `GO stage r2`.

---

## 2) LIVE confirmation (inventory + kod)

| Path | Status |
|---|---|
| `lib/screens/auth/paywall_screen.dart` | **LIVE** — mobile gate gdy `enforceMobilePaywall && !mobileAccessAllowed` (`auth_home_resolver.dart`); też push z `TrialEndingBanner` |
| `lib/screens/auth/subscription_screen.dart` | **LIVE** — gdy `PaywallScreen` widzi `BillingStatus.active` → deleguje tu |
| `lib/widgets/trial_ending_banner.dart` | **LIVE** — `dashboard_home.dart`; **ukryty** na web, child, demo, gdy `!isTrialEndingSoon` |
| `lib/features/settings/generate_recovery_code_flow.dart` | **LIVE import** z `account_settings_section.dart` (tile Konto) — patrz §3 recovery |
| `lib/features/settings/widgets/recovery_code_sheet.dart` | **LIVE** tylko przez powyższy flow |
| `lib/features/messaging/widgets/e2e_unlock_sheet.dart` | **DEAD** (brak call sites poza własnym plikiem) — **poza R2** |
| `lib/widgets/pin_lock_*` | **poza R2** (PIN dropped) |
| `MobileOnboarding` / `OnboardingInfoBox` / `BrandLogo` | **LIVE** shared chrome (Stage 6); R2 **nie** edytuje chrome globalnie — tylko call sites w ALLOWED |

---

## 3) Recovery code — reachability & meaning (po E2E retire)

### Gdzie jest reachable

1. **Ustawienia → Konto → „Kod odzyskiwania”** (`AccountSettingsSection`, key `settings_recovery_code`) → `runGenerateRecoveryCodeFlow` → opcjonalnie `promptPasswordAndUnlockE2e` → `RecoveryCodeSheet`.
2. **Nie** w `settings_screen.dart` bezpośrednio (dlatego `parent_family_role_test` nadal przechodzi asercję „brak `generate_recovery_code_flow` w settings_screen.dart”).
3. **`showE2eUnlockSheet`:** zero importów/call sites w `lib/` poza definicją → dead (zgodnie z decyzją Kingi: nie ruszać).
4. **`ensureE2eUnlockedForChat`:** no-op `return true`.
5. **`AppProvider.unlockE2eWithPassword`:** no-op `async {}`; **`isE2eUnlocked`:** zawsze `true`.
6. Plan `docs/plan-usuniecie-e2e-czatu.md` Faza 0 wprost: usunąć recovery E2E z ustawień — **UI tile został** (Stage 6b TAK), logika czatu już nie.

### Czy nadal meaningful?

**Nie dla produktu czatu.** Recovery miał chronić historię E2E; po `c1164f9` czat = server `KEY_MESSAGES`. Generowanie kodu nadal woła `generateE2eRecoveryCode` / `E2eSessionService`, ale **nie odblokowuje już ścieżki czatu**. Tile = orphaned leftover.

**Wniosek Turn A:** reachable UI, **product-dead**.  
- Jeśli Kinga **SKIP** → nie restylujemy; lista jako dead do cleanup poza R2.  
- Jeśli Kinga **PAINT** → tylko styling w ALLOWED recovery plikach (bez providerów).

---

## 4) App Store guideline 3.1.1 — nota na później (LIST ONLY, nie naprawiamy w R2)

Obecny kod (iOS/mobile):

| Miejsce | Zachowanie dziś |
|---|---|
| `PaywallScreen._startCheckout` / `TrialEndingBanner._order` | `AppProvider.createCheckoutUrl()` → `BillingRepository` `POST /billing/checkout-session` → `openExternalUrl(url)` (Stripe Checkout w przeglądarce) |
| `PaywallScreen._openPortal` / `SubscriptionScreen._openPortal` | `createPortalUrl()` → `POST /billing/portal-session` → `openExternalUrl` (Stripe Customer Portal) |
| `pubspec` | **brak** `in_app_purchase` / StoreKit / RevenueCat |
| Web | paywall nieegzekwowany (`enforceMobilePaywall` false) — Stripe nie dotyczy web produktu |

**Co trzeba by zmienić w osobnym projekcie IAP (nie R2):**

1. Dodać IAP (np. StoreKit 2 / `in_app_purchase`) + produkty subskrypcji w App Store Connect.  
2. Na **iOS** zastąpić ścieżkę „Zapłać w Stripe w przeglądarce” zakupem IAP (3.1.1 digital goods unlock w app).  
3. Backend: walidacja receipt / App Store Server Notifications; mapowanie na `billingStatus` (additive; feature flag).  
4. „Zarządzaj subskrypcją” na iOS → App Store subscriptions management (nie Stripe portal), albo deep-link systemowy.  
5. Zostawić Stripe Checkout/Portal dla **web** / ewentualnie Android według osobnej decyzji.  
6. Copy UI wzmiankujący Stripe; analytics; testy entitlement.  
7. **Nie** mieszać z paint R2.

---

## 5) ALLOWED LIST (Turn B)

| Path | Scope |
|---|---|
| `lib/screens/auth/paywall_screen.dart` | build / styling only — handlers, teksty, stany bez zmian |
| `lib/screens/auth/subscription_screen.dart` | j.w. |
| `lib/widgets/trial_ending_banner.dart` | kolory / typografia / radius (warn z tokenów); logika show/dismiss/order bez zmian |
| `lib/features/settings/generate_recovery_code_flow.dart` | **SKIP** (Kinga GO) — nie edytować |
| `lib/features/settings/widgets/recovery_code_sheet.dart` | **SKIP** (Kinga GO) — nie edytować |
| `lib/l10n/en_overlay.dart` | nie użyte (brak zmian copy) |
| `test/goldens/stage_r2_*.dart` (+ PNG goldens) | warianty 360/390/430 × textScale 1.3/2.0 |
| `test/stage_r2_paywall_actions_test.dart` (nazwa robocza) | widget: tap przycisków → te same metody providera (mock) |
| `test/…` istniejące asercje | zmieniać **tylko** jeśli wizual/string i **lista w PR** |
| `integration_test/screenshots_test.dart` | dojście do paywall/subscription/banner/(recovery) w demo/harness |
| `docs/rebrand/impact-stage-r2.md` | ten raport |
| `docs/rebrand/screens/stage-r2/**` | BEFORE/AFTER screenshoty |

**NOT allowed:** `lib/providers/**`, `lib/data/**`, models, `billing_repository`, `auth_home_resolver` logika, feature flags, backend, `pubspec*`, `web/**`, `e2e_unlock_sheet`, `pin_lock_*`, `MobileOnboarding` global (chyba że Kinga rozszerzy listę — dziś nie).

---

## 6) Symbol / usage map (LIVE; paint targets)

### `PaywallScreen` / `_PaywallScreenState`

| Symbol | Usages |
|---|---|
| `PaywallScreen` | `auth_home_resolver.dart`; `trial_ending_banner.dart` (×2 Navigator push); `test/must_change_password_gate_test.dart` |
| `_startCheckout` | only paywall — calls `createCheckoutUrl` + `openExternalUrl` (**nie zmieniać**) |
| `_openPortal` | only paywall — `createPortalUrl` (**nie zmieniać**) |
| `logout` TextButton | `AppProvider.logout` (**nie zmieniać**) |
| Styles to replace | `AppTheme.errorColor` / `textSecondary`; hard-coded `fontSize: 28` / `w800`; `Colors.white` na spinner; `MobileOnboarding.blue` na TextButton link; radius już via `MobileOnboarding.primaryButton` → `BrandTokens.radius` |

### `SubscriptionScreen` / `_Row`

| Symbol | Usages |
|---|---|
| `SubscriptionScreen` | tylko z `PaywallScreen` gdy `active` |
| `_openPortal` | `createPortalUrl` (**nie zmieniać**) |
| `_formatDate` | lokalne PL miesiące (**nie zmieniać** logiki) |
| Styles | `Colors.white` card + `BorderRadius.circular(18)` → paper + radius 0; `AppTheme.*`; `MobileOnboarding.greenFg` status; fontSize 14 poza skalą T2 → 13/15 |

### `TrialEndingBanner`

| Symbol | Usages |
|---|---|
| `TrialEndingBanner` | `dashboard_home.dart` |
| `shouldShow` / `daysRemaining` | `trial_ending_banner_test.dart` (**asercje logiki bez zmian**) |
| `_order` | `createCheckoutUrl` / fallback push Paywall (**nie zmieniać**) |
| Styles | `MobileOnboarding.amberSoft`/`amberFg` (= już mapowane na tokeny, ale soft = `bg`); **`BorderRadius.circular(16)`** → `BrandTokens.radius` (0); typografia 14 → skala 13/15; przycisk „Zamów” min height ≥ 44 |

### Recovery (conditional)

| Symbol | Usages |
|---|---|
| `runGenerateRecoveryCodeFlow` | `account_settings_section.dart` only |
| `promptPasswordAndUnlockE2e` | only w tym pliku |
| `RecoveryCodeSheet` | only z flow |
| `generateE2eRecoveryCode` | provider — **NOT allowed to change** |
| Styles | `AppTheme.errorColor`/`textSecondary`; sheet `BorderRadius` 24/12; Theme colorScheme fills → BrandTokens |

**Nie zmieniamy:** `createCheckoutUrl`, `createPortalUrl`, `BillingStatus`, `hasMobileEntitlement`, `isTrialEndingSoon`, `resolveAuthenticatedHome`, `enforceMobilePaywall`, analytics names, keys, routes.

---

## 7) Visual plan (Teal v2.0 — alignment Stage 6 / 6b)

- **Background:** `BrandTokens.bg`  
- **Logo:** `BrandLogo(width: 160, height: 44)` jak dziś / Stage 6 auth  
- **Primary CTA:** filled `BrandTokens.brand` / `onBrand`, Hanken 600, min-height 48, radius 0 (reuse `MobileOnboarding.primaryButton` OK — already tokens)  
- **Outline / secondary:** `BrandTokens.line` + olive/ink  
- **Destructive text (Wyloguj):** `BrandTokens.error` (dziś `AppTheme.errorColor` = alias **action/teal** — wizualnie mylące; paint → prawdziwy `--error`)  
- **Warn banner:** `BrandTokens.warn` tekst/ikona/CTA; tło per book (np. `bg` + line), **nie** radius 16  
- **Subscription card:** `BrandTokens.paper` + hair/line, **radius 0** (dziś 18)  
- **Type scale:** tylko 13 / 15 / 17 / 22 / 34; paywall title → `BrandText.l` (pyt. 3), nie 28  
- **Hero Newsreader:** tylko jeśli Kinga wymusi wbrew book §5 — default **nie**  
- **Zero** nowego `Color(0x…)` w tych plikach  

---

## 8) Web impact

- Praca tylko na `rebrand/stage-r2` → PR → `rebrand/integration`. **Nic nie idzie na `main` / Netlify.**  
- `PaywallScreen` / enforce paywall: web już wyłączone w `main.dart` / resolver — **bez zmian logiki**.  
- Shared pliki na branchu rebrand: paint widoczny też gdy ktoś odpali web **z** `rebrand/integration` (nie produkcja).  
- Jeśli web kiedyś pokaże te ekrany — wygląd Teal; **pytanie tylko jeśli Kinga chce inny look web vs mobile** (dziś nie planujemy rozdziału).

---

## 9) Dependent tabs / features

| Area | Impact R2 |
|---|---|
| Start | Banner trial (kolor); demo: banner nadal ukryty |
| Czat / Kalendarz / Finanse / Dokumenty | brak |
| Dziecko | paywall nie dla child; brak |
| Ustawienia | recovery tile tylko jeśli PAINT; Konto layout bez zmian struktury |
| Login / register / onboarding | brak (Stage 6 już) |
| Demo / seed | brak seed billing; harness screenshotów (pyt. 4) |
| Offline / E2E / push / analytics | brak; E2E unlock poza zakresem |
| English overlay | bez nowych kluczy (copy freeze) |
| Payments / Stripe / IAP | **zero** zmian (IAP = nota §4) |

---

## 10) Risk

**LOW** — presentation only; no models/serializers/API/DB/auth/encryption/payments logic/onboarding state.

(Payments **logic** untouched; visual surface is paywall — still LOW per paint-only + Kinga decisions.)

---

## 11) Tests

### Keep green (logika bez zmian asercji)

| Test | Rola |
|---|---|
| `test/billing_entitlement_test.dart` | `hasMobileEntitlement` / `isTrialEndingSoon` |
| `test/trial_ending_banner_test.dart` | `daysRemaining` |
| `test/must_change_password_gate_test.dart` | gate → `PaywallScreen` type |
| `test/generate_recovery_code_test.dart` | provider/E2eSession unit (PASS dziś) |
| `test/stage_6b_settings_test.dart` | string „Kod odzyskiwania” w overlay |
| `test/parent_family_role_test.dart` | settings_screen bez importu flow |

### Gaps → fill in Turn B

1. **Goldeny** `stage_r2`: Paywall locked; Subscription active; TrialEndingBanner; RecoveryCodeSheet **tylko jeśli PAINT**. Warianty szerokości 360/390/430 + textScale 1.3/2.0.  
2. **Widget test** paywall: mock `AppProvider` — tap „Zamawiam i płacę” → `createCheckoutUrl`; tap portal (gdy `billingSource == stripe`) → `createPortalUrl`; tap Wyloguj → `logout`. Dowód: logika nie przeniesiona.  
3. **`integration_test/screenshots_test.dart`:** dopisać ujęcia R2 (harness — pyt. 4).

### Baseline pre-existing failures (nie naprawiamy po cichu)

1. `test/recovery_code_onboarding_test.dart` — `registerWorkspace: no client E2E setup, tour starts at step 2` — Expected `2`, Actual `null`  
2. `test/services/cookie_consent_controller_test.dart` — `first visit shows collapsed banner` — Expected `true`, Actual `false`

---

## 12) Baseline (raw)

### `flutter analyze`

```
258 issues found. (ran in 4.5s)
```

- `error •`: **0**  
- `warning •`: **148** (pre-existing)  
- `info •`: **110** (pre-existing)

### `flutter test`

```
00:21 +461 -2: Some tests failed.
```

Failing (pre-existing):

- `test/recovery_code_onboarding_test.dart: registerWorkspace: no client E2E setup, tour starts at step 2`
- `test/services/cookie_consent_controller_test.dart: first visit shows collapsed banner`

Backend `npm test`: **NOT RUN** (backend not in scope).

---

## 13) Kinga simulator check (PR — 5 steps)

1. Otwórz paywall w stanie test/locked (nie demo entitlement).  
2. Otwórz subscription (active).  
3. Zobacz trial banner (trialing, D−3; nie demo).  
4. (Jeśli PAINT recovery) Ustawienia → Konto → Kod odzyskiwania na test parent `test-rebrand-*`.  
5. Porównaj z brand book v2.0 + Stage 6/6b.

---

## 14) Open questions / notes

- C11 w brand book nadal mówi „Paywall not part of this plan” — **R2 świadomie** restyluje paywall (osobny stage po R1, przed 9).  
- F3 Stripe zostaje na branchu billing wg reguły workspace — R2 **nie** merguje F3 ani nie włącza live Stripe.  
- `AppTheme.errorColor` → alias `BrandTokens.action` (teal): przy restylu użyć `BrandTokens.error` dla snackbarów błędów / Wyloguj.

---

## 15) Turn B results (1 Dec 2026)

### GO applied
- Recovery: **SKIP**
- Paywall / Subscription / TrialEndingBanner: paint done
- Defaults: BrandText.l (no hero), goldens locked+banner+subscription, screenshot harness, no copy

### Commands
```
flutter analyze
259 issues found. (ran in 3.5s)   # 0 errors; +1 info = unused import fixed in golden test

flutter test
00:22 +479 -2: Some tests failed.
```
Pre-existing only:
- `test/recovery_code_onboarding_test.dart`
- `test/services/cookie_consent_controller_test.dart`

R2 suite: `stage_r2_paywall_actions_test` + `stage_r2_billing_shell_test` + keep-green billing/banner/gate — **PASS**.

### Screenshots
- `integration_test/screenshots_test.dart`: push Paywall + Subscription after demo parent.
- Trial banner: NOT RUN in demo (hidden) — goldens only.
- BEFORE/AFTER PNG in `docs/rebrand/screens/stage-r2/`: **NOT RUN** (no simulator capture this turn; goldens under `test/goldens/stage_r2/`).

### Tag / PR
- `pre-stage-r2` tag + PR: **po commit na życzenie Kingi**.
