# Stage W — Impact report (Turn A only)

**Turn:** A — ANALYSIS ONLY (2 Dec 2026)  
**Branch (po GO):** `rebrand/stage-W` from `origin/rebrand/integration` @ `2d7483a5…`  
**Workspace teraz:** `rebrand/add-cta-text-header` (1 commit nad integration: CTA tekstowe; working tree **czyste**)  
**Backend w tym PR:** **brak**  
**REVIEW GATE:** nie (tylko wartości kolorów / prezentacja)

---

## PODSUMOWANIE DLA KINGI

1. **Dla użytkownika:** cała app dostaje kolorystykę Variant A — jaśniejszy muślin tła `#F9F5EF`, ciemnoturkusowy tekst `#082D28`, Rodzic B `#91E4E1`, zwykłe karty muślin `#F5EEE4`, opcjonalnie brzoskwinia `#FED2BF` na wyróżnionych kartach; teal/koral/błędy bez zmian wartości.
2. **Ryzyko:** **ŚREDNIE** — same tokeny to LOW, ale dziś `card` = i Parent B, i pigułka aktywnej zakładki, i tag „zaakceptowany”, i legenda Tata. Po rozdzieleniu `card`→muślin a `parentB`→`#91E4E1` kilka miejsc stanie się prawie niewidocznych albo mylących, jeśli nie dopniemy remapów (pytania poniżej).
3. **Co mogłoby się zepsuć:** pigułka dolnej nawigacji (card na bg ≈ 1.06:1), legenda „Tata” w kalendarzu (dziś `card` zamiast `parentB`), header Start gdy dziecko u drugiego rodzica, kamień Kalendarz w panelu dziecka, kontrast linii `#7AE6D8` na nowym tle, złote goldeny prawie wszystkich ekranów.
4. **Zapobieganie:** tylko wartości tokenów + nowy `highlight` + testy hex/kontrast + regeneracja goldenów; żadnej logiki/API; PR → `rebrand/integration` (nie `main`); hardcody poza theme **nie ruszamy** bez Twojej odpowiedzi; po GO branch świeży z `origin/rebrand/integration`.
5. **Pytania (ponumerowane):**
   1. **Q1 `headerParentB`:** dziś = `card`. Po W `card` = muślin `#F5EEE4`. Czy header Start „dziecko u drugiego rodzica” ma zostać muślinem, czy przejść na Parent B `#91E4E1`?
   2. **Q2 `parentBSoft` / `rowHair`:** dziś oba `#D7F7F3`. Zostawić, czy przesunąć na jaśniejszą wersję `#91E4E1`?
   3. **Q3 `lineColor` `#7AE6D8`:** na nowym bg kontrast **1.37:1**. Zostawić, czy wziąć linię z palety z większym kontrastem? (Zwykłe karty card↔bg = **1.06:1** — brief mówi o 1 px krawędzi; dziś wiele kart ma `hairline`/`lineColor`.)
   4. **Q4 `dataFood` `#7AE6D8` vs Parent B `#91E4E1`:** kontrast między nimi **1.02:1**. Zmienić `dataFood`, żeby Jedzenie ≠ Rodzic B?
   5. **Q5 kamienie dziecka:** Kalendarz (`calendarFill` = `card` → muślin) i Lista (`lineColor` `#7AE6D8`) — zostawić gradienty hardcode, czy dopasować do Variant A?
   6. **Q6 dark mode / `darkGround`:** poza etapem, tak?
   7. **Q7 aktywna pigułka nava** (`parent_bottom_nav_bar` = `BrandTokens.card`): po W prawie zlewa się z tłem. **A)** remap na `parentB` `#91E4E1` **B)** zostaw muślin + 1 px ring brand **C)** inny kolor?
   8. **Q8 legenda Kalendarz „Tata”** używa `BrandTokens.card` (nie `parentB`). Po W marker będzie muślinem. **A)** w Turn B zamień na `parentB` **B)** zostaw (mylące)?
   9. **Q9 `highlight` `#FED2BF`:** live Start **nie ma** osobnej karty „Dziś” (`TodayCard` = **DEAD**, 0 call sites). Header = `headerParentA/B`. Gdzie wstawić `highlight`? **A)** tylko istniejące info/notice bannery (wskaż które) **B)** ożywić/podmienić konkretny widget (jaki?) **C)** na razie dodać token bez użycia w ekranach
   10. **Q10 koral na licznikach:** brief: unread / ważne terminy / secondary button = coral `#F97154` + tekst `#082D28`. Dziś unread = **teal** (`BrandTokens.action` / `AppTheme.errorColor`→action). Czy Stage W **remapuje** te fill’e na `accent`, czy tylko zmieniamy wartości tokenów z tabeli (koral zostaje jak dziś — głównie logo + kamień Czat)?
   11. **Q11 splash / ikona iOS:** Stage 8 ustawił muślin `#F5EEE4`. Po W bg app = `#F9F5EF`. Zostawić splash/ikonę na `#F5EEE4`, czy ujednolicić do `#F9F5EF`?
   12. **Q12 SYNC mobile:** `origin/main` nie ma commitów przed integration. `origin/mobile/main` ma 1 merge commit spoza ancestry integration, ale **zero unikalnej treści** (integration jest do przodu o stage-10 + audyty). Czy idziemy z Stage W **bez** SYNC, a catch-up `mobile/main` osobno później?

---

## 1) Git gate

| Ref | Hash | Date | Subject |
|---|---|---|---|
| `origin/rebrand/integration` | `2d7483a5f6c2ee3a49926b303c84d140e4b0c864` | 2026-12-02 18:22:12 +0100 | Merge PR #44 audit-phase-d-balance |
| `origin/main` | `104250bb86e49a5a04636604bb941f2fe6adbad3` | 2026-11-22 15:13:13 +0100 | Merge PR #7 feature/f2b-on-f3 |
| `origin/mobile/main` | `452a329fbff234dfd5944d08a2e9ce1e277efaa5` | 2026-12-02 11:46:00 +0100 | Merge PR #38 rebrand/integration |

- Working tree: **czyste**
- `origin/rebrand/integration..origin/main` → **0** commitów
- `origin/rebrand/integration..origin/mobile/main` → **1** commit (merge topology); `git diff` drzew: integration **przed** mobile o ~56 plików (stage-10, audyty). Brak unikalnej treści mobile do „wciągania” SYNC-iem `main→integration`.
- Etapy 8, R1, R2, 9: **zmergowane** do integration (także stage-10).
- **Propozycja gate:** Stage W OK bez SYNC z `main`; pytanie Q12 dla Kingi nt. mobile.

Backend: **nie ruszamy**. Railway auto-deploy przy merge backend `main` — nie dotyczy tego PR.

---

## 2) ALLOWED LIST (propozycja Turn B — po odpowiedziach)

### Zawsze (tokeny + docs + testy wartości)

| Path | Scope |
|---|---|
| `lib/theme/brand_tokens.dart` | wartości z tabeli 1 + nowy `highlight`; **nazwy** bez zmian; aliases idą za wartościami |
| `docs/rebrand/coparentes-brand-guidelines.md` | sekcja **Variant A** (tabela 1–4); nie kasować starszych sekcji; wpis §14 Decisions |
| `docs/rebrand/impact-stage-W.md` | ten raport + Turn B |
| `test/theme/brand_tokens_test.dart` | asercje hex → Variant A + `highlight` |
| `test/theme/brand_tokens_contrast_test.dart` | progi kontrastu → nowe liczby |
| `test/goldens/**` | regeneracja goldenów, które padną po zmianie kolorów (lista §7) |
| `docs/rebrand/screens/stage-W/**` | BEFORE/AFTER jeśli robimy smoke screenshoty |

### Warunkowo (tylko po TAK Kingi)

| Path | Gdy |
|---|---|
| `lib/widgets/parent_bottom_nav_bar.dart` | Q7 A/B — remap pigułki |
| `lib/features/calendar/calendar_screen.dart` | Q8 A — legenda Tata → `parentB` (+ ring `#115A51` per brief) |
| `lib/features/parent/widgets/dashboard_home.dart` | Q1 jeśli header ≠ samo `card`; Q9 jeśli highlight na Start |
| widgety bannerów (lista po Q9) | użycie `BrandTokens.highlight` |
| unread badge / thread tile / secondary buttons | Q10 jeśli remap na `accent` + ink |
| `ios/.../LaunchScreen` / AppIcon bg | Q11 jeśli ujednolicić do `#F9F5EF` |
| `lib/features/child/widgets/child_stone_palette.dart` | Q5 jeśli Variant A na kamieniach |
| `BrandTokens.parentBSoft` / `rowHair` / `lineColor` / `dataFood` | Q2–Q4 jeśli zmieniamy wartości |

**Poza listą bez pytania = violation.**  
**Nie w Stage W:** `web/**`, `netlify.toml`, `main`, logika, routes, keys, semantics, analytics, persisted values, fonty, radii, spacing, pliki logo SVG.

---

## 3) Zmiany tokenów (plan)

| token | teraz | Variant A | uwagi |
|---|---|---|---|
| `bg` | `#F5EEE4` | `#F9F5EF` | tło |
| `card` | `#D7F7F3` | `#F5EEE4` | zwykłe karty = muślin; **rozjazd** z Parent B |
| `ink` | `#1D1B17` | `#082D28` | tekst |
| `onBrand` | `#F5EEE4` | `#F9F5EF` | tekst na brand |
| `onBrand2` | `#D7F7F3` | `#91E4E1` | secondary na brand |
| `parentB` | `#D7F7F3` | `#91E4E1` | fill Parent B; tekst = ink |
| `darkText` | `#F5EEE4` | `#F9F5EF` | |
| `darkText2` | `#D7F7F3` | `#91E4E1` | |
| `childBoth` | `#1D1B17` | `#082D28` | = ink |
| **`highlight` (NOWY)** | — | `#FED2BF` | tylko wyróżnione karty |
| bez zmian | brand/parentA/accent/success/warn/error/muted/data*/child* (poza childBoth)/lineColor/parentBSoft/rowHair/… | | do Q2–Q6 |

Aliases (`paper`→bg, `cream`→card, `olive`→ink, `actionFg`→onBrand, `headerParentB`→card, …) **podążają automatycznie**.

---

## 4) Kontrast — przeliczenie Turn A (WCAG relative luminance)

Źródło promptu → **moje liczby** (python, ta sama formuła):

| Para | Prompt | Turn A |
|---|---|---|
| `#082D28` on `#F9F5EF` | 13.7 | **13.65** |
| `#082D28` on `#F5EEE4` | 12.9 | **12.87** |
| `#082D28` on `#FED2BF` | 10.7 | **10.72** |
| `#082D28` on `#91E4E1` | 10.2 | **10.16** |
| `#082D28` on `#F97154` | 5.3 | **5.31** |
| `#115A51` on `#F9F5EF` | 7.4 | **7.42** |
| `#115A51` on `#FED2BF` | 5.8 | **5.83** |
| `#115A51` on `#91E4E1` | 5.5 | **5.52** |
| `#F9F5EF` on `#115A51` | 7.4 | **7.42** |
| `#91E4E1` on `#115A51` | 5.5 | **5.52** |
| `#393630` on `#F9F5EF` | 11.1 | **11.08** |
| `#393630` on `#F5EEE4` | 10.5 | **10.45** |
| `#393630` on `#FED2BF` | 8.7 | **8.71** |
| `#A12106` on `#F9F5EF` | 7.1 | **7.07** |
| `#993002` on `#F9F5EF` | 7.0 | **6.96** |
| `#198779` on `#F9F5EF` | 4.0 | **4.04** (graphics / large only) |

Dodatkowe istotne:

| Para | Ratio | Werdykt |
|---|---|---|
| `#F97154` on `#F9F5EF` / `#F5EEE4` / `#FED2BF` | 2.57 / 2.43 / 2.02 | **NIGDY tekst** coral na light |
| `#7AE6D8` on `#F9F5EF` (`lineColor`) | 1.37 | tylko linie (Q3) |
| `#91E4E1` / `#FED2BF` on bg | 1.34 / 1.27 | **tylko fill**; legenda → ring `#115A51` |
| `card` `#F5EEE4` vs `bg` `#F9F5EF` | **1.06** | karty potrzebują krawędzi |
| `dataFood` vs `parentB` | **1.02** | Q4 |
| `#198779` body on bg | 4.04 | **&lt; 4.5** — już dziś „graphics only”; bez zmiany |

### Pary tekst-na-fill faktycznie w app (po W, przy samym remapowaniu wartości)

| Użycie | Fg / Bg po W | ≥4.5? |
|---|---|---|
| Body / headings | ink / bg, card, highlight, parentB | TAK (13.7–10.2) |
| Meta emphasized (warn) | warn / bg | TAK (~7.0) |
| Primary button | onBrand / brand | TAK (7.4) |
| Labels on dark header | darkText2=`#91E4E1` / brand | TAK (5.5) |
| Chip „U Mamy” | creamLight=onBrand / parentA | TAK |
| Chip „U Taty” | olive=ink / parentB | TAK |
| Accepted tag | brand / card(muslin) | TAK (7.0) |
| Czat stone text | ink / accent | TAK (5.3) |
| Unread badge **dziś** | actionFg / action (teal) | TAK — Q10 jeśli → ink/accent też TAK (5.3) |
| Success jako body | success / bg | **NIE (4.0)** — reguła bez zmian |
| Coral jako tekst na light | — | **zakaz** (już w book) |

Brak nowej pary tekstowej &lt;4.5 wynikającej **wyłącznie** z Variant A (przy zachowaniu reguł fill-only dla `#91E4E1` / `#FED2BF` / coral-as-text).

---

## 5) Gdzie zmienione tokeny widać (ekrany)

Efekt przy **samych wartościach** (bez Q7–Q10 remaps):

| Obszar | Co się zmieni |
|---|---|
| **Start** | tło jaśniejsze; ink ciemnoturkusowy; header u drugiego rodzica = `headerParentB`→muślin (Q1); logo tile na dark header: `card`→`#F5EEE4`; hair lines `lineColor` słabsze na nowym bg; meta „czekające” nadal warn |
| **Czat** | bg/ink; bąbelki/tła `parentB`/`cream`/`paper` — Parent B `#91E4E1`, cream=card=muślin; selected row `card@0.35`; unread nadal teal dopóki Q10 |
| **Kalendarz** | dni Parent B: `parentB`/`parentBSoft` (soft = Q2); legenda Tata dziś `card`→muślin (**Q8**); selected day card `paper`+`lineColor`; setup banner `parentASoft` bez zmian |
| **Finanse** | tła paper/bg; tag accepted: `card`→muślin + brand text; paski/kropki DATA bez zmian (Q4 food); Parent B bloki → `#91E4E1` |
| **Dokumenty / Eksport** | głównie ink/bg przez theme; lokalne fiolety/czerwienie hardcode **zostają** (clash estetyczny, nie Variant A) |
| **Dziecko** | hub bg/ink; kamień Kalendarz fill=`card`→muślin (Q5); Czat coral bez zmian; tekst na coral = ink OK; Lista `#7AE6D8` |
| **Ustawienia / Raporty** | bg/ink/theme; karty settings nadal częściowo `Colors.white` hardcode (**clash**) |
| **Paywall / Subskrypcja / trial banner** | tokeny brand/bg/ink; trial banner bg=bg (nie highlight, chyba Q9) |
| **Auth / onboarding / recovery** | theme + lokalne `Colors.white` na dark hero (role selection) — Q6 dark poza scope |
| **Panel / chrome** | bottom nav pill = card (**Q7 krytyczne**); tab scaffold headerParentB |

---

## 6) Hard-coded kolory poza `lib/theme/` (nie ruszamy bez pytania)

| Miejsce | Kolory | Clash z Variant A? |
|---|---|---|
| `lib/features/child/widgets/child_stone_palette.dart` | hardcode top/shadow; fill przez tokeny | **TAK** jeśli card/parentB się rozjadą (Q5) |
| `lib/theme/app_tokens.dart` | stara paleta teal/blue/amber/… | martwy/legacy względem BrandTokens — estetyczny rozjazd jeśli coś jeszcze czyta |
| `lib/theme/app_theme.dart` dark ThemeData | `#0F1521`, `#161C28`, `#243145`, `Colors.white` | Q6 — poza W |
| `lib/widgets/cookie_consent_banner.dart` | emerald/electric/coral własne | **TAK** wizualnie vs Teal/Variant A (web cookie) |
| `lib/models/messaging.dart` | Material teal/blue/red… | tag colours — nie Variant A |
| `lib/config/message_tags.dart` | Google-ish blue/red/green | j.w. |
| `lib/screens/documents/documents_screen.dart` | purple/red Material | j.w. |
| `lib/features/settings/widgets/settings_card.dart`, `ios_settings_accordion.dart` | `Colors.white` / iOS gray | **TAK** vs „no pure white new” — istniejące white zostaje |
| `lib/widgets/pin_lock_overlay.dart`, `message_send_countdown_bar.dart`, expense sheets | `Colors.white` | istniejące |
| `lib/widgets/language_flag.dart` | flagi PL/EN | OK (flagi) |
| PDF / splash hex w assets | Stage 8 `#F5EEE4` | Q11 |

`finance_view_math.dart` — tylko `childBoth` token (pójdzie z ink). `models/calendar.dart` — bez kolorów hex.

---

## 7) Goldeny — które się zmienią

Prawie **wszystkie** live goldeny rasterują bg/ink/parentB/card → regeneracja w Turn B po update-goldens:

- `stage_1b`, `stage_1c` (logo na tle)
- `stage_2` Start
- `stage_3` Kalendarz
- `stage_4` / `5a` / `5b` / `5d` / `5f` Finanse
- `stage_6` auth, `stage_6b` Ustawienia
- `stage_7` / `7b` dziecko
- `stage_10` Czat
- `stage_r1` Raporty, `stage_r2` paywall/trial/subscription

W PR: lista każdej zmienionej asercji hex/kontrast + każda PNG golden.

---

## 8) Symbole / usages (live)

| Symbol | Zmiana | Usages (skrót) |
|---|---|---|
| `BrandTokens.bg` / `paper` / `solaceSoft` / `rejectSoft` | wartość | scaffold, theme surface, soft tags, messaging bg, splash-adjacent |
| `BrandTokens.card` / `cream` / `headerParentB` | wartość (+ semantyka!) | nav pill, accepted tag, logo tile dark, calendar legend Tata, child calendar stone, selected chat tint, theme progress track |
| `BrandTokens.ink` / `olive` / `onColor` / `childBoth` | wartość | tekst, ikony active, finance math childBoth |
| `BrandTokens.onBrand` / `actionFg` / `creamLight` / `darkText` | wartość | CTA na brand, dark header primary |
| `BrandTokens.onBrand2` / `darkText2` | wartość | secondary na dark header |
| `BrandTokens.parentB` | wartość | custody fills, chat bubbles other, finance strips, roleColor |
| `BrandTokens.highlight` | **nowy** | 0 usages dziś — tylko po Q9 |
| Routes / providers / API / keys / analytics | **bez zmian** | — |

---

## 9) Web / zależne funkcje

- PR tylko → `rebrand/integration`. **`main` / Netlify nietknięte.**
- Shared Flutter: po merge do integration web build z integration (nie z `main`) zobaczy Variant A dopiero gdy/jeśli kiedyś zintegrujecie — **nie pushujemy na main**.
- Checklista zależności: Start, Czat, Kalendarz, Finanse, Dokumenty, Dziecko, Ustawienia, auth/onboarding/recovery, demo, offline, E2E, push, EN overlay, analytics — **kolory tylko**; logika bez zmian. Appearance/dark: Q6.
- Cookie banner / Documents purple: bez zmian w W → możliwy wizualny rozjazd (opisany, nie fixowany).

---

## 10) Ryzyko

**MEDIUM (ŚREDNIE)** — prezentacja, ale semantyczny rozdział `card` vs `parentB` może zepsuć czytelność nava i legendy bez Q7/Q8. Nie HIGH (brak API/DB/auth/E2E/payments models).

---

## 11) Testy

| Suite | Rola w W |
|---|---|
| `test/theme/brand_tokens_test.dart` | **zaktualizować** hex |
| `test/theme/brand_tokens_contrast_test.dart` | **zaktualizować** minima |
| wszystkie `test/goldens/*` | regeneracja PNG |
| reszta unit | bez zmian asercji biznesowych |

### Baseline Turn A (raw)

```
flutter analyze
258 issues found. (ran in 4.2s)
```

Breakdown: **0** `error •`, **148** `warning •`, **110** `info •` (pre-existing; nie fixujemy).

```
flutter test
00:26 +487 -20: Some tests failed.
```

**Pre-existing / poza known_failures — nie naprawiamy po cichu w Stage W:**

| Plik | Uwaga |
|---|---|
| `test/known_failures.txt` → recovery_code_onboarding + cookie_consent | tracked |
| `test/finance_balance_test.dart` (4) | po audit Phase D — asercje vs nowe saldo |
| `test/rebrand_baseline/finance_baseline_test.dart` | j.w. |
| `test/stage_r1_report_test.dart` (parity finance) | j.w. |
| `test/goldens/stage_3_calendar_test.dart` (4) | fail już na baseline |
| `test/goldens/stage_4_finance_test.dart` (6) | fail już na baseline |
| `test/goldens/stage_5a_finance_decision_test.dart` (1) | fail już na baseline |
| `test/stage_7b_calendar_messaging_test.dart` | chrome parent |

Backend `npm test`: **NOT RUN** (backend poza scope).

---

## 12) Open questions → WAITING

Zob. punkty 1–12 w PODSUMOWANIU. Bez odpowiedzi na **Q7, Q8, Q9, Q10** Turn B albo zostawi słabe UI, albo wyjdzie poza „tylko wartości”.

---

WAITING FOR KINGA: GO / NO-GO
