# Coparentes — Brand & UI Guidelines (direction F-v3)

Version 1.0 · 29 Nov 2026 · Scope: the Coparentes app (parent app + child panel). Social media / reels are out of scope.

---

## 0. Instructions for the agent (read first)

You are implementing or reviewing UI for **Coparentes**, a co-parenting app for separated/divorced parents (Polish market, UI copy in Polish).

1. Treat every **MUST / MUST NOT** below as a hard rule. If a request conflicts with one, stop and ask the product owner (Kinga) instead of guessing.
2. Use the **design tokens** in section 3 verbatim (copy the CSS block). Never invent a new colour, font, radius or shadow.
3. Anything marked **`TODO (not decided)`** has not been decided. Do not fill it in on your own. Leave it as is and flag it in your summary.
4. Do not change product functionality when restyling. Change only the visual layer, plus copy where section 10 says so.
5. After building a screen, run the checklist in section 13 and report the result.
6. Ask before any change that cannot be undone. Never write files outside the paths you were given.

---

## 1. Brand in one sentence

Calm, adult, trustworthy, "Swiss" editorial look: warm muslin paper, deep olive ink, one terracotta colour reserved for actions, and two acqua tones that always mean the two parents. The look comes from type, lines and whitespace, not from decoration.

### Hard rules

- **MUST:** use terracotta `#963417` **only** for actions (primary buttons, the "+" add action, Accept, the active Month/Week toggle, the "+ Zatwierdź" confirm button). Never use it for decoration, headings, dates or data.
- **MUST:** dark acqua `#3F6A62` = **Parent A** (Mama / Ty) and light acqua `#A8C6C0` = **Parent B** (Tata / Marek), everywhere: calendar, finance, legends, chips.
- **MUST:** use square corners (`border-radius: 0`) on all cards, buttons, inputs, tags and tabs. The only round elements are small dots (7–10 px) and the child-panel stones.
- **MUST:** separate content with 1 px lines and whitespace instead of filled boxes. Avoid heavy "square blocks".
- **MUST NOT** use any of the following:
  - gradients (one exception: the child-panel stones and top overlay, section 9),
  - purple or violet,
  - blue (the old app's blue is out),
  - emoji,
  - illustrations or mascots,
  - faces on shapes,
  - glassmorphism,
  - neon.
- **MUST:** keep text contrast at **4.5:1 or higher** (WCAG 2.1 AA). Large text (24 px and up, or 18.66 px bold and up) and UI graphics need **3:1 or higher**. See section 4.
- **MUST:** make touch targets at least **44 × 44 px**.

---

## 2. Logo

Files are in `AI /00_logo_i_paleta/`:
- `logo_poziome.svg`: horizontal, sign plus wordmark.
- `logo_znak.svg`: the sign only, two houses with arcs.

The source SVGs use placeholder colours that MUST be replaced:

| Part | Source colour in SVG | Brand colour |
|---|---|---|
| Left house | `#22B4A1` | acqua `#628981` |
| Right house | `#7D2495` | terracotta `#963417` |
| Arcs | `#F97154` | solace `#CF893A` |
| Wordmark "Coparentes" | `#393630` | olive `#3B3F21` |

- On light backgrounds, place the logo directly on muslin `#F5EEE4`.
- On dark backgrounds (olive or ink), place the logo on a cream pill: background `#F7EEE0`, fully rounded ends (this pill is the only allowed rounded container), padding 16 px × 30 px.
- On the dashboard header, the sign (`logo_znak`) may sit on the horizon line, in place of the former "sun" motif.
- Minimum size and clear space: `TODO (not decided)`
- Monochrome version: `TODO (not decided)`

---

## 3. Colour

### 3.1 Core palette

| Token | Hex | Name (PL) | Role |
|---|---|---|---|
| `--bg` | `#F5EEE4` | Muślin | **App background**. Chosen 29 Nov 2026 and replaces `#F7EEE0`. |
| `--paper` | `#FFFCF6` | Papier | Inputs, hover rows, optional raised surface |
| `--cream-light` | `#F7EEE0` | Krem jasny | Text on terracotta / acqua dark / dark grounds; logo pill |
| `--cream` | `#EAD2B0` | Krem | Card or tag fill, secondary text on dark |
| `--olive` | `#3B3F21` | Oliwka | Primary text, 1 px lines, icons, frames |
| `--ink` | `#2A2D16` | Atrament | Deepest text (editorial screens), dark header band |
| `--muted` | `#4F5240` | Oliwka szara | Secondary text, descriptions, inactive tabs |
| `--hair` | `#DDDFCB` | Linia | Hairline separators between rows |
| `--action` | `#963417` | Terakota | **Actions only** |
| `--acqua` | `#628981` | Acqua | Accent, large text, graphics, category colour |
| `--parent-a` | `#3F6A62` | Acqua ciemna | Parent A (Mama / Ty) |
| `--parent-a-soft` | `#BFD5D0` | — | Parent A day fill in the calendar |
| `--parent-b` | `#A8C6C0` | Acqua jasna | Parent B (Tata / Marek) |
| `--parent-b-soft` | `#E7EFEC` | — | Parent B day fill in the calendar |
| `--solace` | `#CF893A` | Solace (miód) | Decorative accent, horizon line, active-tab underline, dots. **Never as text on a light background.** |
| `--solace-soft` | `#F3DDB8` | — | "Pending" status background |
| `--warn` | `#7A4A12` | — | Text on `--solace-soft` |
| `--reject-soft` | `#EFD5C8` | — | "Rejected" status background (text: `--action`) |
| `--gold` | `#7A5A2E` | Brąz złoty | Small editorial numerals (I., II., III.), "zł" suffix. Darkened from `#8A6A3A`, which failed AA at 4.34:1. |
| `--plus` | `#2F5A52` | — | Positive amounts (+) in finance |
| `--on-color` | `#14160A` | Atrament głęboki | Text on acqua, solace and cream fills (child panel) |

### 3.2 Dark ground (dashboard "Noc", optional dark sections)

| Token | Hex | Role |
|---|---|---|
| `--dark-ground` | `#3B3F21` | Screen background |
| `--dark-band` | `#2A2D16` | Header band behind the main heading |
| `--dark-line` | `#CF893A` | 1 px line under the band (horizon) |
| `--dark-text` | `#F7EEE0` | Primary text |
| `--dark-text-2` | `#EAD2B0` | Labels |
| `--dark-muted` | `#B9B89E` | Secondary text |

An app-wide dark mode has not been decided: `TODO (not decided)`

### 3.3 Header tint by where the child is (dashboard)

| State | Header background |
|---|---|
| Child is with Parent A | `#BDD2CD` (muted acqua) |
| Child is with Parent B | `#E6C3B2` (muted terracotta tint; decorative, not an action) |

### 3.4 Data colours (finance)

Categories:

| Category | Hex |
|---|---|
| Szkoła | `#628981` |
| Zdrowie | `#CF893A` |
| Zajęcia | `#3F6A62` |
| Ubrania | `#B0703A` |
| Jedzenie | `#8A8F4A` |
| Wakacje | `#A8C6C0` |
| Inne | `#6F6B55` |

Colours for user-added categories cycle through `#7E9A6A`, `#C9A26A`, `#4E7C8A`, `#9C7A55`.

Children:

| Child | Hex |
|---|---|
| Franek | `#CF893A` |
| Zosia | `#628981` |
| Oboje | `#3B3F21` |

The child names are sample data. Real children get colours in this order: `TODO (not decided)`.

Data colours appear only as **dots (7–10 px), thin bars (3–8 px) or a 4 px left stripe**. Never use them as text or as large fills.

### 3.5 CSS tokens (copy as is)

```css
:root{
  --bg:#F5EEE4; --paper:#FFFCF6; --cream-light:#F7EEE0; --cream:#EAD2B0;
  --olive:#3B3F21; --ink:#2A2D16; --muted:#4F5240; --hair:#DDDFCB;
  --action:#963417; --action-fg:#F7EEE0;
  --acqua:#628981; --parent-a:#3F6A62; --parent-a-soft:#BFD5D0; --parent-b:#A8C6C0; --parent-b-soft:#E7EFEC;
  --solace:#CF893A; --solace-soft:#F3DDB8; --warn:#7A4A12; --reject-soft:#EFD5C8;
  --gold:#7A5A2E; --plus:#2F5A52; --on-color:#14160A;
  --serif:'Newsreader', Georgia, serif;
  --sans:'Hanken Grotesk', system-ui, -apple-system, 'Segoe UI', sans-serif;
  --radius:0; --line:1px solid var(--olive); --hairline:1px solid var(--hair);
  --gutter:16px; --tap:44px;
}
```

---

## 4. Contrast (WCAG 2.1, computed with the standard relative-luminance formula)

| Foreground | Background | Ratio | Allowed use |
|---|---|---|---|
| `#2A2D16` ink | `#F5EEE4` | 12.3:1 | any text |
| `#3B3F21` olive | `#F5EEE4` | 9.5:1 | any text |
| `#4F5240` muted | `#F5EEE4` | 7.0:1 | any text |
| `#963417` terracotta | `#F5EEE4` | 6.5:1 | any text (actions only) |
| `#2F5A52` plus | `#F5EEE4` | 6.7:1 | any text |
| `#7A5A2E` gold | `#F5EEE4` | 5.5:1 | any text |
| `#3F6A62` acqua dark | `#F5EEE4` | 5.3:1 | any text |
| `#628981` acqua | `#F5EEE4` | 3.4:1 | **large text / graphics only** |
| `#CF893A` solace | `#F5EEE4` | 2.5:1 | **decoration only, never text** |
| `#F7EEE0` cream | `#963417` terracotta | 6.5:1 | button label |
| `#F7EEE0` cream | `#3F6A62` acqua dark | 5.3:1 | chip label |
| `#3B3F21` olive | `#A8C6C0` acqua light | 6.0:1 | chip label |
| `#3B3F21` olive | `#EAD2B0` cream | 7.5:1 | card text |
| `#7A4A12` warn | `#F3DDB8` | 5.6:1 | "Pending" tag |
| `#963417` | `#EFD5C8` | 5.4:1 | "Rejected" tag |
| `#F7EEE0` | `#3B3F21` dark ground | 9.5:1 | any text |
| `#CF893A` solace | `#3B3F21` dark ground | 3.8:1 | large text / accents only |
| `#B9B89E` | `#2A2D16` | 7.0:1 | secondary text on dark |
| `#14160A` | `#628981` acqua | 4.7:1 | text on acqua stone |
| `#14160A` | `#CF893A` solace | 6.4:1 | text on solace stone |

---

## 5. Typography

Two families, both from Google Fonts:

| Role | Family | Weights | Use |
|---|---|---|---|
| Display / editorial | **Newsreader** (optical size 6..72) | 400, 500, 600 (+ italic 400) | Screen titles, section titles, large amounts, dates in lists, list item titles on editorial screens |
| UI | **Hanken Grotesk** | 400, 500, 600, 700 | Everything else: body, labels, buttons, tabs, inputs, tags |

- Turn on `font-variant-numeric: tabular-nums` for all amounts and tables.
- Use `-webkit-font-smoothing: antialiased`.
- Language is Polish, so always test diacritics (ą ę ł ń ó ś ź ż).
- The child panel uses **Hanken Grotesk only** (see section 9).

### Type scale (phone, 390 px wide)

| Token | Family / weight | Size / line-height | Letter-spacing | Example |
|---|---|---|---|---|
| `display-xl` | Newsreader 500 | 88–90 px / 0.9 | −0.045em | Settlement balance "361,00" |
| `display` | Newsreader 600 | 40–42 px / 1.02 | −0.6 px | Dashboard heading "Franek jest u taty…" |
| `h1` | Newsreader 500 | 40 px / 1.0 | −0.01em | Screen title "Wydatki", "Nowy wydatek" |
| `h2` | Newsreader 500 | 30 px / 1.05 | −0.01em | Section title "Ostatnie operacje" |
| `amount-l` | Newsreader 500 | 54 px / 1.0 | −0.03em | Monthly total |
| `date-l` | Newsreader 400 | 30 px / 1.0 | −0.01em | Date group header "26 lis" |
| `nav-item` | Newsreader 600 | 24–27 px / 1.1 | 0 | Dashboard menu "Czat z Markiem" |
| `item` | Newsreader 500 | 19 px / 1.2 | 0 | List item title (editorial) |
| `body` | Hanken 400 | 15 px / 1.45 | 0 | Body text |
| `body-strong` | Hanken 600 | 15 px | 0 | List item title (non-editorial) |
| `small` | Hanken 400 | 12.5–13 px / 1.4 | 0 | Meta lines, notes |
| `eyebrow` | Hanken 600–700, UPPERCASE | 10.5–12 px | 0.2em (≈ 1.2–2.4 px) | "SALDO ROZLICZEŃ", "DZIŚ · SOBOTA 28.11" |
| `tag` | Hanken 600, UPPERCASE | 9.5–11 px | 0.06em | "DO AKCEPTACJI" |
| `button` | Hanken 600 | 15 px (editorial: 13.5 px UPPERCASE, +0.04–0.06em) | — | "Dodaj wydatek" |
| `tab` | Hanken 500 / active 700 | 12–13 px | 0.04em | Bottom navigation |

---

## 6. Layout & spacing

- **Grid:** single column, flush left (Swiss).
  - Phone: 4 columns.
  - Boards and desktop: 12 columns.
  - Content max width is 36 rem (576 px) for single-column screens and 72 rem for the calendar on desktop.
- **Base unit:** 4 px. Allowed steps: 4, 8, 12, 16, 24, 32, 48 px (and 2 px for tight gaps).
- **Side gutter:** at least 16 px, plus `env(safe-area-inset-*)`.
  - The dashboard "Noc" uses 26 px.
  - Unifying these to one value: `TODO (not decided)`.
- **Vertical rhythm:**
  - 48 px (3 rem) between major sections on editorial screens.
  - 24 px between related blocks.
  - 12–16 px inside a block.
- **List rows:**
  - Padding 14 px (0.85–0.9 rem) top and bottom.
  - A 1 px `--hair` line between rows.
  - The section title sits above a 1 px `--olive` line.
- **Bottom navigation:**
  - Fixed, 1 px top line, 44 px tall items, plus the bottom safe-area inset.
  - Leave 96 px (6 rem) of bottom padding on scrolling content so nothing hides under it.
- **Status bar / top:** start content 32–36 px from the top on light screens.
  - On the dashboard "Noc", the header band runs from the top to under the heading, with 64 px top padding.

---

## 7. Shape, lines, elevation

- **Radius:** 0 everywhere. Exceptions:
  - dots and status circles (50%),
  - the logo pill on dark grounds,
  - child-panel stones.
- **Lines:**
  - 1 px `--olive` under section titles and around inputs.
  - 1 px `--hair` between rows.
  - The dark horizon line is 1 px `--solace`.
- **Emphasis frame** (single important block, e.g. a balance card in non-editorial layouts): 5 px `--olive` border. Use at most one per screen.
- **Shadows:** none in the parent app. Allowed only for phone mock-ups on marketing boards and for the child-panel stones.
- **Textures:** none in the parent app. Child panel only: the olive grass background.

---

## 8. Components

### 8.1 Buttons

| Type | Style |
|---|---|
| Primary (action) | bg `--action`, text `--cream-light`, Hanken 600 15 px, min-height 48 px, padding 0 18 px, radius 0, hover `brightness(1.08)` |
| Secondary | transparent, 1 px `--olive` border, text `--olive`, same size |
| Text link | Newsreader italic 16 px with an arrow "→", or Hanken 600 with a 1 px underline |
| Icon button | 44 × 44 px, line icon 20–22 px |

Each screen has one primary action. Destructive actions (Odrzuć, i.e. Reject) are secondary, never red-filled.

### 8.2 Navigation

- The bottom bar uses words only, with no icons, in this order: **Start · Czat · Kalendarz · Finanse · Dziecko**.
- The active item gets weight 700 and a 2 px underline in `--solace`. Inactive items are `--muted`.
- Sub-screens have a back link "← Przegląd" / "← Wróć" at the top-left (Hanken 600, 44 px tall).
- Segmented toggles (Miesiąc / Tydzień): the active option is filled with `--action` and has `--cream-light` text.

### 8.3 Sections & lists

- Dashboard menu: numbered rows **01–04** (11 px number, `nav-item` title, one meta line, arrow → on the right), with 1 px lines between rows.
- Editorial sections (finance): a small roman numeral (I., II., III.) in `--gold` eyebrow style above the `h2` title, then a 1 px `--olive` line.
- Date groups: a `date-l` header, then rows.

### 8.4 Tags / status

These are square, UPPERCASE `tag` style, padding 3 px 7 px.

| Status | Background | Text |
|---|---|---|
| Do akceptacji (pending) | `#F3DDB8` | `#7A4A12` |
| Zaakceptowany (accepted) | `#E7EFEC` | `--olive` |
| Odrzucony (rejected) | `#EFD5C8` | `#963417` |
| Oddane (settled) | transparent, 1 px `--hair` border | `--muted` |

Parent chips: Mama is `--parent-a` with cream text, and Tata is `--parent-b` with olive text.

### 8.5 Inputs

- 1 px `--olive` border, bg `--paper`, padding 11 px 12 px, 15 px text, radius 0.
- The amount field is 32 px bold.
- Labels are Hanken 700, 12.5 px, placed above the field.
- The upload drop-zone has a 1.5 px dashed `--olive` border on `--paper`.

### 8.6 Calendar

Month grid:
- Each day cell is filled with the caring parent's soft colour (A `#BFD5D0`, B `#E7EFEC`).
- The legend uses the strong colours (A `#3F6A62`, B `#A8C6C0`).
- Today is marked with an olive square around the date number.
- Days outside the month are muted.

Week view:
- The 7 days are stacked as rows (96 px label column plus content), with a large serif date number and a small parent tag.
- The **whole row is clickable** and opens the "Wybrany dzień" (selected day) panel. There is no separate "+ Termin" button in the week view.

Care plan:
- Changes apply only after "+ Zatwierdź", the primary action.
- Supported rhythms: co drugi tydzień (alternating weeks), 2-2-3, 5/2, weekend co drugi (alternating weekends).

### 8.7 Finance (approved direction: "E — editorial")

Balance:
- An eyebrow line, an italic serif sentence ("Marek ma Ci oddać", i.e. "Marek owes you"), the `display-xl` amount with "zł" in `--gold` italic, and a note saying which dates are counted.
- No frame.

Quick actions: a vertical list of rows with an icon on the right. The rows are:
- Dodaj (Add, in terracotta),
- Skanuj paragon (Scan receipt),
- Rozlicz (Settle),
- Eksport PDF.

"Do decyzji" (To decide):
- Pending items added by the other parent show Accept (primary) and Reject (secondary) buttons inline.
- Your own pending items show the line "czeka na akceptację Marka" (waiting for Marek's approval).

Month section:
- Total, who paid (a two-colour bar in parent colours), per-child totals and per-category list.
- Each category has a dot, its share in %, and its amount.

Operations:
- Grouped by date.
- The right-hand column shows the **effect on the user's balance**: "+" in `--plus`, "−" in olive.
- Pending amounts are grey, with "po akceptacji" (after approval).
- Rejected amounts are struck through, with "nie liczy się" (does not count).
- Settled amounts are grey, with "rozliczone" (settled).

Business rules:
- No child support (alimenty).
- Payments are only recorded, never transferred.
- OCR reads the amount only, and the parent confirms it.
- Split options sit in a dropdown: 50/50, 60/40, 70/30, 40/60, 30/70, 100% payer, 100% other parent.
- The default categories (Szkoła, Zdrowie, Zajęcia, Ubrania, Jedzenie, Wakacje, Inne) can be extended with "+ Dodaj własną kategorię" (add your own category).

### 8.8 Account creation flow

Screens, in order: Powitanie (Welcome) → O Tobie (About you) → Zgody (Consents) → Zaproś (Invite) → Dodaj dziecko (Add child) → Start.

- The counter reads "Krok X z 4" (step X of 4) and is shown with 4 progress bars.
- Steps 3 and 4 have no "Wstecz" (Back) button.
- The tab is named **"Zaproszenie"** (Invitation). Never use "Dołączanie" (Joining).
- No demo-mode link.

### 8.9 Icons

- Line icons only: stroke 1.8–1.9 px, round caps and joins, 20–24 px, in `currentColor`.
- **No icons inside coloured circles** (removed at Kinga's request). Prefer words over icons.
- Icon set: `TODO (not decided)`

---

## 9. Child panel (for children and teenagers)

A separate visual mode. It must appeal to both small children and teenagers: no faces, no mascots, no illustrations.

- **Background:** dense grass texture in olive tones (asset `grass-olive.png`), plus a top overlay `linear-gradient(rgba(24,26,12,.55), rgba(24,26,12,0))` 300 px high for text legibility.
- **Text on grass:** `--cream-light`.
  - Greeting: "Cześć, Franek!", Hanken 700, 40 px, letter-spacing −1.2 px, text-shadow `0 2px 10px rgba(20,22,10,.5)`.
  - Sub-line: "Dziś śpisz u taty.", Hanken 600, 15 px.

**Four stones** are the four entry points. They are irregular, smooth, pebble-like ellipses, about 300 px wide, slightly rotated, filling most of the screen and bleeding off its edges.

| Stone | Fill | Gradient top | Shadow tint | Text |
|---|---|---|---|---|
| Plan na dziś | `#963417` | `#AE4A27` | `#5B1A08` | `#F7EEE0` |
| Kalendarz | `#EAD2B0` | `#F6E6CC` | `#7A6A4F` | `#14160A` |
| Czat | `#CF893A` | `#DE9D50` | `#6B4210` | `#14160A` |
| Lista | `#628981` | `#77A098` | `#2C4943` | `#14160A` |

**Stone "button" effect.** This is the only place gradients are allowed. It has five layers:
1. a vertical gradient from the "gradient top" colour to the fill,
2. an inset top highlight in white at 45%, about 2.5 px,
3. an inset bottom shade in black at 22%, about 5 px,
4. a contact shadow `0 1.5px 1.2px rgba(0,0,0,.4)`,
5. a soft tinted drop shadow: blur 11 px, y +12 px, in the shadow-tint colour at 65%.

**Stone labels:**
- Name: Hanken 700, 35 px, letter-spacing −0.6 px.
- Hint ("3 sprawy", "basen w środę", "2 nowe"): Hanken 600, 17 px.
- Each label is rotated slightly (−6° to +5°).

Each stone opens one level deeper. Those screens and the contents of "Lista" are `TODO (not decided)`.

---

## 10. Copy & voice

- Polish. Simple, warm, neutral toward both parents, never blaming.
- Use "Mama / Tata" or first names. "Ty" means the logged-in parent.
- Write dates as "pon. 30.11, 17:00" in short form, or "30 lis" in lists. Write amounts as "1 186,49 zł" (space thousands separator, comma decimal).
- Every statistic needs a source line. Example: "Źródło: GUS, „Sytuacja demograficzna Polski” …".
- No emoji, and no exclamation marks in UI copy, except in marketing.

---

## 11. Do / Don't

| Do | Don't |
|---|---|
| Lines, whitespace, big serif numbers | Filled card grids, heavy square blocks |
| Terracotta = action only | Terracotta for headings, dates or decoration |
| Two acqua tones = two parents | A third parent colour, or blue |
| Words in the bottom navigation | Icon-only navigation |
| Small colour dots for categories and children | Icons in coloured circles |
| Flat colour in the parent app | Gradients, purple, neon, glass, emoji, illustrations |

---

## 12. Open decisions (`TODO (not decided)`)

1. Logo minimum size, clear space, monochrome version.
2. App-wide dark mode.
3. Unifying the side gutter: 16 px (finance, calendar) vs 26 px (dashboard "Noc").
4. Icon set.
5. Motion and animation guidelines.
6. Child-panel inner screens and "Lista" content.
7. Order of child colours beyond two children.
8. Existing screens still use the old background `#F7EEE0` and need to be migrated to `#F5EEE4`.
   - The finance preview "E" also needs two fixes: change its active-tab underline from terracotta to solace, and change its numerals from `#8A6A3A` to `#7A5A2E`.

---

## 13. Review checklist (run after every screen)

- [ ] Only tokens from section 3 are used.
- [ ] Terracotta appears only on actions.
- [ ] Parent A and B colours are correct and consistent with the legend.
- [ ] Every text pair is in section 4, or measures ≥ 4.5:1 (large text ≥ 3:1).
- [ ] Radius is 0 everywhere except the allowed exceptions.
- [ ] No gradients, emoji, purple, blue or illustrations (child-panel stones excepted).
- [ ] Newsreader is used for titles, amounts and dates, and Hanken Grotesk for UI.
- [ ] Touch targets are ≥ 44 px, and content is not hidden under the bottom nav.
- [ ] Works at 360–430 px width with no horizontal scroll, and Polish diacritics render correctly.

---

## 14. Decisions log

Overrides the guidelines where they differ. Precedence: (1) this table → (2) brand guidelines → (3) mock-ups.

| # | Topic | Decision | Status |
|---|---|---|---|
| C1 | Web version | **Absolutely untouched.** Web and mobile share one Flutter codebase; Netlify builds the web from `main`. Mobile work: rebrand/* branches → mobile release branch (identified or created in Stage 0a). Nothing ever merges into `main`; SYNC is one-way `main` → mobile. Backend changes are additive only, so the web keeps working. | Kinga, 29 Nov (12:06) |
| C2 | Testing | CI (GitHub Actions) on every PR + screenshot script per stage; Kinga's 10-minute SIMULATOR CHECK after every visible stage; **Kinga tests the whole app live in TestFlight at the end** (Stage 9). No Android (does not exist yet). | Kinga, 29 Nov |
| C3 | Status `disputed` | Label **"Sporny"** (not "Odrzucony"). It is not a final rejection. Disputed expenses are shown with the dispute reason and do not count to the balance **only if** the existing balance logic already excludes them (verify; do not change balance logic). | Kinga, 29 Nov |
| C4 | Registration & login | **They work today → visual only** (colours, fonts, spacing, logo, visible copy that is not consent text). Steps, order, skip behaviour and logic stay exactly as today. The earlier "Pomiń / Później" change is withdrawn. | Kinga, 29 Nov (12:06) |
| C5 | Split & PDF receipts | Both already work on the web, and it is the same code. Stages 5b and 5d first VERIFY on the iOS simulator; change only presentation. If the code path is web-only (kIsWeb, dart:html, pdf.js) or fails on iOS: STOP and give Kinga 2–3 options (code in `main` is not changed). | Kinga, 29 Nov (12:06) |
| C6 | Small brand elements | App icon, splash, notification icon etc. are in scope (Stage 8). | Kinga, 29 Nov |
| C7 | Colour-scheme picker (`AppColorScheme`) | Keep the enum and the stored server value unchanged; every option resolves to the brand palette; hide the picker in Settings. | Default — Kinga to confirm |
| C8 | Dark theme | Force `ThemeMode.light` in the mobile app until a dark spec exists (avoids a half-old/half-new dark UI). Hide the dark-mode toggle; do not change the stored preference. | Default — Kinga to confirm |
| C9 | Bottom tabs | Keep today's tabs (Start, Czat, Kalendarz, Finanse, Dokumenty + Eksport flag), restyled per guidelines §8.2 (words, solace underline). Overrides the tab list in guidelines §8.2 until Kinga decides about "Dziecko". | Default — Kinga to confirm |
| C10 | Child panel "Lista" stone | Opens the existing child to-do list. | Default — Kinga to confirm |
| C11 | Paywall instructions (22 Nov) | Not part of this plan. | Default |
| C12 | Code reviewer | **No developer (Kinga, 29 Nov 12:20).** REVIEW GATE = AI REVIEW GATE (section B2) + 7-day test-family soak for 5e. Previous text, kept for reference: a human developer (one-off paid review, approx. 2–4 h per PR — reviewers' estimate) approves on GitHub the PRs of 5e (app and backend), Stage 6 if Turn A finds anything beyond styling, and any SYNC with logic conflicts, before merge. All other stages: CI + branch protection + Kinga's check. The developer also approves the release PR (integration → release branch). Name of the developer: ______. **Hard stop:** if no name by the end of Stage 4, stage 5e does not start; the other stages continue. Stage 9 can run, but the release PR cannot be merged until a named developer approves it (then 5e is excluded from that release). | Recommended — Kinga to decide |
| C14 | Kill switches | The only new backend feature (batch settle + 1-hour undo, 5e) has a server flag (settings row), default OFF. ON only for the fake test family during simulator and Stage 9 TestFlight checks; ON for everyone only after the Stage 9 release reaches users; OFF in one step if something goes wrong. | After review |
| C15 | Rollout | App Store phased release (7 days). No Android. | After review |
| C18 | End of the mobile fork | **Decided (Kinga, 29 Nov 12:18): the web is dealt with later, under its own plan (option A).** The mobile branches are a temporary fork. Original options: how web and mobile come back together — A) the web adopts the rebrand later under its own plan; B) the brand is switched by a build-time flag (`--dart-define=BRAND=v2`) so both can live on `main` again — only under its own reviewed plan with the same web-untouched rules; C) keep separate. A SYNC that conflicts in more than 10 files or in logic files STOPS and goes through the AI REVIEW GATE (B2). | Kinga, 29 Nov |
| C16 | Custom categories | **Dropped.** Only today's categories (Stage 5c removed). No backend change for categories. | Kinga, 29 Nov (12:06) |
| C17 | Settle undo | A settle is stored as one "Rozliczenie z <data>" record. **Either parent can undo it within 1 hour** (server time); after that it is final. | Kinga, 29 Nov (12:06) |
| C13 | Czat & Dokumenty | Next phase (after this plan). Now: only automatic theme changes from Stage 1; no layout/logic changes. | Kinga, 29 Nov |

Source: plan section C (`coparentes-rebrand-plan-cursor-v9.md`), appended in Stage 0a (29 Nov 2026).
