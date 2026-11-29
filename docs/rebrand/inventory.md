# Stage 0c — inventory (LIVE/DEAD, baseline map)

## 1) Routes/screens inventory (LIVE vs DEAD)

### Auth gate i role
- `lib/main.dart` -> `_AppGate` -> `resolveAuthenticatedHome(...)` (**LIVE**)
- `lib/screens/auth/auth_home_resolver.dart` (**LIVE**, resolver)
  - parentA/parentB -> `ParentDashboard`
  - child -> `ChildDashboard`
  - observer -> `UnsupportedRoleScreen`
  - mustChangePassword -> `MustChangePasswordScreen`

### Parent dashboard tabs (LIVE)
- `lib/features/parent/parent_dashboard.dart` (**LIVE**)
  - Tab `Start`: `lib/features/parent/widgets/dashboard_home.dart`
  - Tab `Czat`: `lib/features/messaging/messaging_screen.dart`
  - Tab `Kalendarz`: `lib/features/calendar/calendar_screen.dart`
  - Tab `Finanse`: `lib/features/finance/finance_screen.dart`
  - Tab `Dokumenty`: `lib/screens/documents/documents_screen.dart`
  - Tab `Eksporty` (feature flag): `lib/screens/exports/exports_screen.dart`

### Child dashboard tabs (LIVE)
- `lib/features/child/child_dashboard.dart` (**LIVE**)
  - Tab `Dzisiaj`
  - Tab `Kalendarz` (ten sam `CalendarScreen`)
  - Tab `Rodzina` (family messaging channel)
  - Tab `Lista` (checklista dziecka)

### Duplicated folders (`lib/features/X` vs `lib/screens/X`)
- Kalendarz:
  - `lib/screens/calendar/calendar_screen.dart` = **DEAD WRAPPER** (tylko `export ...`)
  - `lib/features/calendar/calendar_screen.dart` = **LIVE**
- Finanse:
  - `lib/screens/finance/finance_screen.dart` = **DEAD WRAPPER**
  - `lib/features/finance/finance_screen.dart` = **LIVE**
- Child:
  - `lib/screens/child/child_dashboard.dart` = **DEAD WRAPPER**
  - `lib/features/child/child_dashboard.dart` = **LIVE**
- Dashboard:
  - `lib/screens/dashboard/parent_dashboard.dart` = **DEAD WRAPPER**
  - `lib/features/parent/parent_dashboard.dart` = **LIVE**

## 2) Hard-coded colors, radius, fonts, gradients

### Hard-coded `Color(0x...)` by file (counts, snapshot from scan)
- `lib/theme/app_tokens.dart`: 32
- `lib/theme/app_theme.dart`: 27
- `lib/screens/auth/role_selection_screen.dart`: 26
- `lib/widgets/cookie_consent_banner.dart`: 19
- `lib/models/app_color_scheme.dart`: 18
- `lib/utils/messaging_helpers.dart`: 10
- `lib/models/calendar.dart`: 10
- `lib/features/child/child_dashboard.dart`: 9
- `lib/widgets/mobile_onboarding_chrome.dart`: 8
- `lib/widgets/message_compose_bar.dart`: 7
- `lib/models/messaging.dart`: 7
- `lib/screens/documents/documents_screen.dart`: 6
- `lib/widgets/language_flag.dart`: 5
- `lib/features/settings/settings_screen.dart`: 4
- `lib/features/finance/finance_screen.dart`: 4
- `lib/features/messaging/widgets/message_bubble.dart`: 4
- `lib/models/user.dart`: 4
- `lib/models/finance.dart`: 4

### Radius constants / `*.circular(...)` (top usage)
- `lib/screens/auth/role_selection_screen.dart`: 22
- `lib/theme/app_theme.dart`: 15
- `lib/features/child/child_dashboard.dart`: 9
- `lib/features/parent/widgets/dashboard_home.dart`: 9
- `lib/features/settings/settings_screen.dart`: 9
- `lib/widgets/custody_schedule_wizard.dart`: 9

### Gradients (top usage)
- `lib/screens/auth/role_selection_screen.dart`: 3
- `lib/widgets/brand_widgets.dart`: 2
- `lib/widgets/cookie_consent_banner.dart`: 2
- `lib/features/child/child_dashboard.dart`: 1
- `lib/features/finance/finance_screen.dart`: 1

### Fonts
- App bundled fonts (pubspec):
  - `DMSans` family (`Regular`, `Medium`, `SemiBold`)
  - assets: `NotoSans-Regular.ttf`, `NotoSans-Bold.ttf` (PDF)
- Login screen uses helper names `_loginPoppins` / `_loginInter`, but both map to `fontFamily: 'DMSans'` in `lib/screens/auth/role_selection_screen.dart`.
- `test/fonts/` currently contains:
  - `Poppins-Bold.ttf`
  - `Poppins-Medium.ttf`
- `Inter` TTF file: **nie znaleziony w repo** (nie zgaduję ścieżki, brak pliku).

## 3) AppColorScheme + appearance profile
- Flutter usage (`AppColorScheme`) found in:
  - `lib/providers/app_provider.dart`
  - `lib/models/user.dart`
  - `lib/features/settings/settings_screen.dart`
  - `lib/data/serializers/api_serializers.dart`
  - `lib/data/repositories/auth_repository.dart`
  - `lib/models/app_color_scheme.dart`
- Backend field for profile appearance:
  - literal `appearance-profile` / `appearanceProfile` **nie występuje**,
  - equivalent active field is `colorScheme` in backend serializer and auth update flow:
    - `src/services/serializers.js`
    - `src/routes/auth.js`
    - `src/services/authService.js`

## 4) OLD constant -> NEW token mapping (v0 draft)
Docelowe tokeny brandowe będą finalnie dopięte w późniejszych stage’ach. W 0c mapujemy roboczo (1 stara stała -> 1 token):

| OLD constant (source) | NEW token (target) | Context |
|---|---|---|
| `AppTheme.primaryTeal` | `Brand.Action.Primary` | CTA / akcje |
| `AppTheme.parentAColor` | `Brand.ParentA` | parent A chips/labels |
| `AppTheme.parentBColor` | `Brand.ParentB` | parent B chips/labels |
| `AppTheme.childColor` | `Brand.Child` | child UI accents |
| `AppTheme.surfaceColor` | `Surface.Default` | page surface |
| `AppTheme.cardColor` | `Surface.Card` | cards/panels |
| `AppTheme.textPrimary` | `Text.Primary` | główna treść |
| `AppTheme.textSecondary` | `Text.Secondary` | wtórna treść |
| `AppTheme.dividerColor` | `Border.Subtle` | delimitery |
| `AppTheme.errorColor` | `Semantic.Error` | błędy |
| `AppTheme.warningColor` | `Semantic.Warning` | ostrzeżenia |
| `AppTheme.successColor` | `Semantic.Success` | sukces |

### EXCEPTIONS list (do zamknięcia w późniejszych stage)
- `lib/screens/auth/role_selection_screen.dart`: marketing gradient/login shell ma dedykowane kolory i nie powinien automatycznie mapować się na action terracotta.
- `lib/features/child/child_dashboard.dart`: child animated gradient header ma własne wartości i wymaga osobnej decyzji tokenowej.
- `lib/widgets/cookie_consent_banner.dart`: semantyczne barwy stanu cookies mogą wymagać wyjątku względem standardowych CTA.

## 5) Finance inventory
- Statusy (`lib/models/finance.dart`):
  - `pending` -> "Oczekuje"
  - `accepted` -> "Zaakceptowany"
  - `disputed` -> "Sporny"
  - `settled` -> "Rozliczony"
- Jak saldo liczy statusy (`lib/providers/finance_provider.dart`):
  - saldo "kto zapłacił" bierze tylko `accepted` + `settled`
  - `pending` + `disputed` nie liczą się do paid balance
- Split presets (`lib/features/finance/widgets/add_expense_sheet.dart`):
  - `50/50`, `70/30`, `80/20`, `100/0`
- Kategorie (tamże):
  - `Szkoła`, `Zdrowie`, `Zajęcia`, `Ubrania`, `Jedzenie`, `Transport`, `Inne`
- OCR flow:
  - `AddExpenseSheet` -> `ReceiptAttachmentPicker` -> `parseReceipt`
  - input: zdjęcie/paragon image (camera/gallery; web bez camera)
  - PDF in OCR: **nie znaleziono wsparcia** (picker tylko obrazy)
- Dispute flow:
  - bottom sheet `dispute_expense_sheet.dart`
  - status transition walidowany backendem (`forbidden_status_transition` obsłużone w UI)
- Settle flow:
  - status update do `settled` z `FinanceScreen`/expense actions
- Export flow:
  - `FinanceScreen` -> `ExportsProvider` -> create export job / download

## 6) Calendar inventory
- Main calendar widget:
  - `lib/features/calendar/calendar_screen.dart`
  - month grid uses `lib/widgets/google_style_month_calendar.dart`
- Week view/day panel:
  - renderowane w `CalendarScreen` + widgets pod `lib/features/calendar/widgets/`
- Schedule wizard:
  - `lib/widgets/custody_schedule_wizard.dart`
  - trigger z nagłówka kalendarza i banneru setup
- Approval flow:
  - schedule proposal accept/reject przez `_respondToSchedule(...)` (CalendarScreen)
  - swap requests przez `swap_request_sheet.dart`, `swap_reject_sheet.dart`, `exception_request_sheet.dart`

## 7) Child dashboard — sections/actions
- Section `Dzisiaj`: greeting, plan dnia, custody info, mood buttons
- Section `Kalendarz`: child view calendar
- Section `Rodzina`: family messaging channel
- Section `Lista`:
  - create list
  - add/edit/delete checklist item
  - toggle done/undone

## 8) Registration inventory
- Entry: `lib/screens/auth/role_selection_screen.dart`
- Flows:
  - login (adult)
  - login (child)
  - register workspace
  - join workspace (adult)
  - join child account
- State machine (UI-level):
  - `_AuthMode` = `login | register | join | joinChild`
  - `_Audience` = `adult | child`
- Recovery code / keys:
  - AppProvider methods around recovery and re-keying (`lib/providers/app_provider.dart`)
  - settings flow: `lib/features/settings/generate_recovery_code_flow.dart`
  - E2E service: `lib/services/e2e_session_service.dart`

## 9) Czat & Dokumenty (next phase prep)

### Front screens/widgets/providers
- Messaging:
  - `lib/features/messaging/messaging_screen.dart`
  - `lib/features/messaging/thread_screen.dart`
  - key widgets: `thread_tile.dart`, `message_bubble.dart`, `new_thread_sheet.dart`, `e2e_unlock_sheet.dart`, `inline_chat_panel.dart`
  - provider: `lib/providers/messaging_provider.dart`
- Documents:
  - screen: `lib/screens/documents/documents_screen.dart`
  - provider: `lib/providers/documents_provider.dart`
- Exports:
  - screen: `lib/screens/exports/exports_screen.dart`
  - provider: `lib/providers/exports_provider.dart`

### Backend API routes
- Threads: `src/routes/threads.js`
- Documents: `src/routes/documents.js`
- Exports: `src/routes/exports.js`

### E2E / ThreadKey touchpoints
- thread key endpoints in backend:
  - `GET /threads/:threadId/keys/mine`
  - `POST /threads/:threadId/keys/family-sync`
- front references:
  - `lib/services/e2e_session_service.dart`
  - `lib/features/messaging/widgets/e2e_unlock_sheet.dart`
  - `lib/features/messaging/widgets/e2e_chat_gate.dart`

### Tests already present (selected)
- `test/message_reactions_test.dart`
- `test/providers/messaging_decrypt_cache_test.dart`
- `test/services/e2e_family_sync_test.dart`
- `test/finance_balance_test.dart`

## 10) Brand assets inventory
- App icon sources:
  - `assets/branding/coparentes-app-icon-1024.png` (pubspec launcher icons)
  - iOS asset catalogs in `ios/Runner/Assets.xcassets/**`
- Native splash:
  - iOS launch assets: `ios/Runner/Assets.xcassets/LaunchImage.imageset/**`
  - Android splash drawables: `android/app/src/main/res/drawable*/launch_background.xml`
- PDF export header/fonts:
  - `lib/services/export_pdf_service.dart`
  - fonts loaded from `assets/fonts/NotoSans-Regular.ttf` and `NotoSans-Bold.ttf`
- Email templates (backend):
  - `src/utils/mailer.js` (`sendInviteEmail`, `sendOtpEmail`, `sendPasswordResetLinkEmail`, `sendRecoveryCodeEmail`, `sendWeeklyStatsEmail`)

## 11) Web-only vs shared code hotspots (finance/auth/export)
- `kIsWeb` / web-specific branches found in:
  - `lib/providers/app_provider.dart`
  - `lib/data/repositories/auth_repository.dart` (cookie auth handling)
  - `lib/features/finance/finance_screen.dart` (OCR launch source handling)
  - `lib/screens/auth/role_selection_screen.dart`
  - `lib/services/push/push_registration_service.dart`
  - `lib/services/cookie_consent/cookie_consent_controller.dart`
- `dart:html` files:
  - `lib/services/cookie_consent/cookie_consent_storage_web.dart`
  - `lib/services/analytics/clarity_bridge_web.dart`
  - `lib/services/analytics/ga_bridge_web.dart`
  - `lib/utils/app_browser_back_web.dart`
  - `lib/utils/open_url_web.dart`
  - `lib/utils/file_download_web.dart`

## 12) Rough effort per stage (high-level)
- Stage 1a (tokens + foundations): **M**
- Stage 1b (auth shell consistency): **M/H**
- Stage 2 (dashboard + child surfaces): **H**
- Stage 3 (calendar): **H**
- Stage 4 (finance): **H**
- Stage 5 (chat/documents/exports + backend flags): **H**
- Stage 6+ cleanup/exception closeout + regressions: **M/H**

## 13) Notes / unknowns
- Inter TTF physically present in repo: **nie znaleziono**.
- Pełne wyliczenie wszystkich wyjątków z mapowania tokenów do poziomu `file:line` zostanie domknięte etapami ekranowymi (Stage 1+); w 0c zrobiono inventory bazowe i listę obszarów ryzyka.
