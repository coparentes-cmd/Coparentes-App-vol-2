# Final review — Stage 9 (2 Dec 2026)

Decyzja Kingi (Turn B): **zostaw kolory które są** — zero token-swap na byłej liście EXCEPTION.  
Ten plik = backlog wizualny + a11y + input do **C13** (Czat & Dokumenty).

Branch: `rebrand/stage-9` · wersja app: **`1.1.0+1`** · inventory EXCEPTION: **pusta**.

---

## 1) Była EXCEPTION list — uzasadnienie „bez zmiany koloru”

| Plik | Co zostało | Dlaczego nie ruszamy w 9 |
|---|---|---|
| `lib/widgets/cookie_consent_banner.dart` | Blue `#0080FF` / link `#0A5ECB`, gradient emerald→electric→coral, hard greys, radius 12–999 | Semantyka cookies + layout; Kinga: zostaw kolory. Backlog / ewentualnie C13-adjacent |
| `lib/screens/auth/role_selection_screen.dart` | `Colors.white`, `AppTheme.yellowColor`, lokalne radius 14/18 | Colour leave; radius = layout — nie Stage 9 |
| `lib/features/child/child_dashboard.dart` | Grass fade `Color(0x00181A0C)` + `LinearGradient` | Księga §9 **zezwala** na stones/overlay — to nie jest dług do tokenów |

---

## 2) Czat — off-brand (input **C13**)

| Plik | Off-brand |
|---|---|
| `lib/features/messaging/messaging_screen.dart` | `BorderRadius.circular(18/24/10)` sheets/tiles |
| `lib/features/messaging/thread_screen.dart` | radius 24 |
| `lib/features/messaging/widgets/message_bubble.dart` | grey/dark `Color(0xFF2A2F3A)` itd.; radius 8–12 |
| `lib/features/messaging/widgets/general_inbox_tile.dart` | radius 12–14 |
| `lib/features/messaging/widgets/category_chip.dart` | radius 20 |
| `lib/widgets/message_compose_bar.dart` | iOS greys `#EFEFF4` / `#F7F7F9`; radius 22 |
| `lib/widgets/message_reaction_widgets.dart` | greys; pill radius 999 |
| `lib/widgets/message_status_indicator.dart` | `_readBlue = #34B7F1` (blue) |
| `lib/widgets/message_tag_widgets.dart` | pill 999 |
| `lib/config/message_tags.dart` | Material blue/red/green |
| `lib/models/messaging.dart` | status colours (teal/blue/red/orange Material) |
| `lib/features/messaging/widgets/thread_tile.dart` | `AppTokens` legacy |
| `lib/features/messaging/widgets/e2e_unlock_sheet.dart` | dead UI po E2E retire — cleanup C13/osobno |

**Nie zmieniać layoutu/logiki w C13 bez osobnego planu.** Do C13: tokeny + radius 0 (z wyjątkami §7) + bez blue/purple.

---

## 3) Dokumenty / Eksport — off-brand (input **C13**)

| Plik | Off-brand |
|---|---|
| `lib/screens/documents/documents_screen.dart` | purple panels `#F3E5F7` / `#6A1B7A` / `#EBD3F2`; Material red; radius 12–24; `AppTheme.softShadow` |
| `lib/screens/exports/exports_screen.dart` | radius 8/10/14/20 (sheet top 20) |

Purple poza logo = naruszenie księgi §1 — priorytet C13.

---

## 4) Inne leftovery (nie C13, nie Stage 9)

| Plik | Notatka |
|---|---|
| `lib/theme/app_tokens.dart` | Legacy purple/blue/teal chips; nadal import w nav / thread_tile — cleanup później |
| `lib/widgets/custody_schedule_wizard.dart` | radius 8/12 |
| `lib/features/settings/widgets/settings_card.dart` | radius 16 + white (częściowo poza 6b paint) |
| `lib/features/settings/widgets/ios_settings_accordion.dart` | iOS greys + radius 7/12 |
| `lib/theme/app_theme.dart` dark hardcodes | Dark forced off (TD5/C8) — nie priorytet |
| `lib/services/export_pdf_service.dart` | `PdfColors.blue800` przy nadawcy; PDF radius 6 |
| `AppTheme.errorColor` = `BrandTokens.action` (teal) | 38 call sites — wygląd „błąd” = CTA teal; **Kinga zostawiła** w 9; osobna decyzja później |
| `lib/widgets/language_flag.dart` | barwy flag narodowych — OK |
| Child stones (`child_stone*.dart`) | §9 — OK |

---

## 5) Contrast (§4) — audyt read-only

**OK (tokeny brand):** ink/muted/brand/warn/error na `bg`/`card`/`brand` wg tabeli księgi.

**Do pilnowania / C13:**
- Cookie blue links — off palette (zostawione).
- Czat read-receipt blue; bubble greys — C13.
- Dokumenty purple text — C13; coral nigdy jako tekst na light.
- `success` `#198779` @ 3.8:1 — tylko large/graphics; sprawdzić body text przy C13.
- `AppTheme.errorColor` = teal — mylący kontrast semantyczny (nie WCAG fail na `bg`, ale zły sens).

**A11y:**
- Goldeny stage_* pokrywają wiele ekranów @ textScale 2.0 / szer. 360–430.
- VoiceOver labels na kluczowych ekranach: **Kinga** w smoke / TestFlight (poniżej).
- Tap ≥ 44: brand tokens `tap`; banner/paywall R2 już sprawdzane goldenami.

---

## 6) Co Stage 9 zrobił (bez zmiany kolorów ekranów)

- Usunięto nieużywane **Poppins / Inter** (assets, pubspec, OFL, test fonts).
- Usunięto @Deprecated **zero-usage**: `primaryDark`, `primaryLight`, `brandHeaderBlue`, `cardColor`, `immutableBadge`, `observerColor`, `radiusLg`, `radiusXl`, `BrandTokens.space2`.
- Bump wersji → **`1.1.0+1`**.
- Inventory EXCEPTION → **pusta**.
- Docs: ten plik + `release.md` + notatki testerów.

---

## 7) Smoke / screenshots Stage 9

Pełna sekcja E + VoiceOver: **Kinga** na symulatorze / TestFlight (patrz `release.md`).  
Screenshot script BEFORE/AFTER: status w `impact-stage-9.md` Turn B (Desktop/iCloud = ryzyko codesign → prefer `~/development/...`).
