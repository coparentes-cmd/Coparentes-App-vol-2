# Coparentes — Brand & UI Guidelines (palette "Teal opiekuńczy", dashboard v7)

Version 2.0 · 30 Nov 2026 · Scope: the Coparentes app (parent app + child panel). Social media, reels and the website are out of scope.
Replaces version 1.0 (palette F, 29 Nov 2026), which is kept as `coparentes-brand-guidelines-v1-paleta-F.md`.
Reference screen: "Pulpit rodzica · wersja 7" (artifact https://claude.ai/artifact/69dQJcsrNeUHf4DukKhgxB, PDF `rebranding/teal-opiekunczy/pulpit-rodzica-teal-wersja-7.pdf`). Rated 9/10 by three reviewers (visual design, UI, graphic design) on 30 Nov 2026.

---

## 0. Instructions for the agent (read first)

You are implementing or reviewing UI for **Coparentes**, a co-parenting app for separated/divorced parents (Polish market, UI copy in Polish).

1. Treat every **MUST / MUST NOT** below as a hard rule. If a request conflicts with one, stop and ask the product owner (Kinga) instead of guessing.
2. Use the **design tokens** in section 3 verbatim (copy the CSS block). Never invent a new colour, font, size, radius or shadow.
3. Anything marked **`TODO (not decided)`** has not been decided. Do not fill it in on your own. Leave it as is and flag it in your summary.
4. Anything marked **`PROPOSAL`** is a suggestion that Kinga has not approved yet. Use it only in previews, not in production code, until it is approved.
5. Do not change product functionality when restyling. Change only the visual layer, plus copy where section 10 says so.
6. After building a screen, run the checklist in section 13 and report the result.
7. Ask before any change that cannot be undone. Never write files outside the paths you were given.

---

## 1. Brand in one sentence

Calm, caring, trustworthy "Swiss" look: a warm off-white page, near-black ink, one deep teal for the brand and all actions, a light teal that marks the other parent, and orange only for what is waiting for you. The look comes from type, lines and whitespace, not from decoration.

### Hard rules

- **MUST:** use brand teal `#115A51` for the brand, all actions (primary buttons, the "+" add action, Accept, the active tab, links such as "Wszystkie →") and for **Parent A** (Ty, the logged-in parent).
- **MUST:** use light teal `#D7F7F3` (card) for **Parent B** (the other parent, e.g. Marek), everywhere: dashboard header, calendar, finance, legends, chips.
- **MUST:** use "uwaga" orange `#993002` **only** for things that wait for the user's reaction ("1 nowa wiadomość", "1 do akceptacji · 120 zł"). These lines are also the only bold meta lines.
- **MUST:** use coral `#F97154` **only inside the logo** and in the child-panel "Czat" stone (section 9). Never use coral as text on a light background (2.7:1).
- **MUST:** separate content with 1 px lines and whitespace instead of filled boxes.
- **MUST:** square corners (`border-radius: 0`) on cards, buttons, inputs, tags and list rows. Allowed exceptions are listed in section 7.
- **MUST NOT** use any of the following:
  - gradients (one exception: the child-panel stones and grass overlay, section 9),
  - purple or violet (one exception: the original logo, section 2),
  - blue,
  - emoji,
  - illustrations or mascots,
  - faces on shapes,
  - glassmorphism,
  - neon,
  - numbered menu rows (01–04),
  - coloured badges or pills behind dates.
- **MUST:** keep text contrast at **4.5:1 or higher** (WCAG 2.1 AA). Large text (24 px and up, or 18.66 px bold and up) and UI graphics need **3:1 or higher**. See section 4.
- **MUST:** make touch targets at least **44 × 44 px** (bottom-bar items: 56 px tall).

---

## 2. Logo

Files are in `AI /00_logo_i_paleta/`:
- `logo_poziome.svg`: horizontal, sign plus wordmark.
- `logo_znak.svg`: the sign only, two houses with arcs.

**The logo is used in its ORIGINAL colours. Do not recolour it** (decision by Kinga, 30 Nov 2026).

| Part | Colour |
|---|---|
| Left house | `#22B4A1` (teal, the base of the palette) |
| Right house | `#7D2495` (purple; the only purple allowed in the app) |
| Arcs | `#F97154` (coral) |
| Wordmark "Coparentes" | `#393630` |

Placement:
- On the app background `#F5EEE4`: place the logo directly, no tile.
- On a coloured header (dashboard): place the sign (`logo_znak`) on a **logo tile**:
  - size 46 × 46 px, padding 7 px (the sign fills about 70% of the tile), `border-radius: 10px`,
  - bottom-right corner of the header, 20 px from the right edge, bottom aligned with the last line of the handover info (24 px from the header bottom), top aligned with the first line of that info,
  - tile colour: `#F5EEE4` on the light header (`#D7F7F3`), `#D7F7F3` on the dark header (`#115A51`), so the tile is never the brightest spot on a dark ground.
- Minimum size: the sign is never smaller than 32 px wide.
- Clear space around the full logo: `TODO (not decided)`
- Monochrome version: `TODO (not decided)` (the graphic-design reviewer suggested one for small sizes; Kinga chose the original colours for the dashboard).

---

## 3. Colour

All colours come from the logo palette and its HSL shades (source: `palety/coparentes-teal-opiekunczy.pdf`). HSL method: hue and saturation stay; lighter = l + (0.96 − l) · t; darker = l · (1 − t). Base teal = `#22B4A1` (left house of the logo).

### 3.1 Core palette

| Token | Hex | Name (PL) | Derived from | Role |
|---|---|---|---|---|
| `--bg` | `#F5EEE4` | Tło (muślin) | — | App background |
| `--card` | `#D7F7F3` | Karty | Teal +90% | Parent B, light dashboard header, active-tab pill, accepted tag, logo tile on dark header |
| `--ink` | `#1D1B17` | Tekst | — | Primary text, headings, icons |
| `--muted` | `#393630` | Tekst 2 | — | Secondary text, meta lines, inactive tabs, eyebrows |
| `--line` | `#7AE6D8` | Linie | Teal +50% | 1 px separators, frames; Parent A day fill in the calendar |
| `--brand` | `#115A51` | Marka / CTA | Teal −50% | Brand, actions, links, Parent A, dark dashboard header, "your" dates |
| `--accent` | `#F97154` | Akcent | Koral | Logo arcs, "Czat" stone only. **Never text on light.** |
| `--success` | `#198779` | Sukces | Teal −25% | Success icons and graphics, large text only (4.2:1) |
| `--warn` | `#993002` | Uwaga | Pomarańcz `#FC753B` −50% | Things waiting for the user's reaction |
| `--error` | `#A12106` | Błąd | Koral −50% | Errors, "Odrzucony" (rejected) |
| `--on-brand` | `#F5EEE4` | — | = `--bg` | Text on `--brand` |
| `--on-brand-2` | `#D7F7F3` | — | = `--card` | Secondary text on `--brand` |
| `--row-hair` | `#D7F7F3` | — | = `--card` | Very light hairline between sub-rows ("Najbliższe" events) |

### 3.2 Dark ground (dark dashboard header, optional dark sections)

| Token | Hex | Role |
|---|---|---|
| `--dark-ground` | `#115A51` | Background |
| `--dark-text` | `#F5EEE4` | Primary text |
| `--dark-text-2` | `#D7F7F3` | Labels, secondary text |
| `--dark-line` | `#7AE6D8` | 1 px lines (5.4:1 against the ground) |

An app-wide dark mode has not been decided: `TODO (not decided)`

### 3.3 Dashboard header by where the child is

| State | Header background | Text | Bottom line |
|---|---|---|---|
| Child is with the other parent (Parent B) | `#D7F7F3` | `#1D1B17`, labels `#393630` | 2 px `#115A51` |
| Child is with you (Parent A) | `#115A51` | `#F5EEE4`, labels `#D7F7F3` | none |

### 3.4 Data colours (finance)

- Category colours (Szkoła, Zdrowie, Zajęcia, Ubrania, Jedzenie, Wakacje, Inne, user categories): `TODO (not decided)`. The Teal palette does not have enough distinct colours for 7+ categories. Until decided, show the category as text and do not colour-code it.
- Child colours (Franek, Zosia, Oboje): `TODO (not decided)`.
- When data colours are decided, they appear only as **dots (7–10 px), thin bars (3–8 px) or a 4 px left stripe**, never as text or large fills.

### 3.5 CSS tokens (copy as is)

```css
:root{
  --bg:#F5EEE4; --card:#D7F7F3; --ink:#1D1B17; --muted:#393630; --line:#7AE6D8;
  --brand:#115A51; --on-brand:#F5EEE4; --on-brand-2:#D7F7F3;
  --accent:#F97154; --success:#198779; --warn:#993002; --error:#A12106;
  --parent-a:#115A51; --parent-a-day:#7AE6D8; --parent-b:#D7F7F3; --parent-b-day:#D7F7F3;
  --serif:'Newsreader', Georgia, serif;
  --sans:'Hanken Grotesk', system-ui, -apple-system, 'Segoe UI', sans-serif;
  --fs-xs:13px; --fs-s:15px; --fs-m:17px; --fs-l:22px; --fs-hero:34px;
  --sp-1:4px; --sp-2:8px; --sp-3:12px; --sp-4:16px; --sp-5:24px; --sp-6:32px; --sp-7:48px;
  --gutter:20px; --tap:44px; --tab-h:56px;
  --radius:0; --radius-tile:10px; --radius-pill:16px;
  --hairline:1px solid var(--line);
}
```

---

## 4. Contrast (WCAG 2.1, computed with the standard relative-luminance formula)

| Foreground | Background | Ratio | Allowed use |
|---|---|---|---|
| `#1D1B17` ink | `#F5EEE4` bg | 14.9:1 | any text |
| `#393630` muted | `#F5EEE4` bg | 10.5:1 | any text |
| `#115A51` brand | `#F5EEE4` bg | 7.0:1 | any text (links, actions, your dates) |
| `#993002` warn | `#F5EEE4` bg | 6.6:1 | any text |
| `#A12106` error | `#F5EEE4` bg | 6.7:1 | any text |
| `#198779` success | `#F5EEE4` bg | 3.8:1 | **large text / graphics only** |
| `#F97154` coral | `#F5EEE4` bg | 2.4:1 | **logo and decoration only, never text** |
| `#7AE6D8` line | `#F5EEE4` bg | 1.3:1 | **lines only** (decorative separators) |
| `#1D1B17` ink | `#D7F7F3` card | 15.1:1 | any text |
| `#393630` muted | `#D7F7F3` card | 10.6:1 | any text |
| `#115A51` brand | `#D7F7F3` card | 7.1:1 | any text (active tab, accepted tag) |
| `#993002` warn | `#D7F7F3` card | 6.7:1 | any text |
| `#F5EEE4` | `#115A51` brand | 7.0:1 | button label, dark header text |
| `#D7F7F3` | `#115A51` brand | 7.1:1 | secondary text on dark |
| `#7AE6D8` | `#115A51` brand | 5.4:1 | lines and text on dark |
| `#1D1B17` ink | `#7AE6D8` line | 11.6:1 | text on Parent A day fill |
| `#1D1B17` ink | `#F97154` coral | 6.2:1 | text on the "Czat" stone |

---

## 5. Typography

Two families, both from Google Fonts:

| Role | Family | Weights | Use |
|---|---|---|---|
| Hero | **Newsreader** (optical size 6..72) | 500 | **One line per screen only**: the dashboard day sentence ("Franek jest u taty do poniedziałku 17:00"), or the main amount on a finance screen |
| UI | **Hanken Grotesk** | 400, 500, 600, 700 | Everything else: section names, body, meta, dates, labels, buttons, tabs, inputs, tags |

- Turn on `font-variant-numeric: tabular-nums` for all amounts, dates and tables.
- Use `-webkit-font-smoothing: antialiased`.
- Language is Polish, so always test diacritics (ą ę ł ń ó ś ź ż).

### Type scale (phone, 390 px wide) — exactly five sizes

| Token | Size / line-height | Family / weight | Use |
|---|---|---|---|
| `hero` | 34 px / 1.1 | Newsreader 500 | Dashboard day sentence; main amount |
| `l` | 22 px / 1.2, letter-spacing −0.01em | Hanken 600 | Section names in the dashboard menu ("Czat z Markiem"), screen titles |
| `m` | 17 px / 1.4 | Hanken 500 | List items ("Przekazanie u Ciebie"), body text |
| `s` | 15 px / 1.4 | Hanken 400 (urgent: 600 in `--warn`) | Meta lines under items, handover info, "Wszystkie →" (600), buttons (600) |
| `xs` | 13 px / 1.3 | Hanken 600 | Eyebrows in UPPERCASE with 0.12em tracking ("DZIŚ", "NAJBLIŻSZE"), dates in lists ("30 LIS", 0.04em), tab labels (500, active 700), tags |

- Do not use any other size. 11 px is not allowed (too small for this audience).
- Bold (600–700) is reserved for section names, urgent meta lines, active tab and buttons. Do not bold anything else.

---

## 6. Layout & spacing

- **Grid:** single column, flush left (Swiss). Phone: 4 columns. Boards and desktop: 12 columns. Content max width 36 rem (576 px) for single-column screens.
- **Spacing scale:** 4, 8, 12, 16, 24, 32, 48 px only.
- **Side gutter:** 20 px, plus `env(safe-area-inset-*)`.
- **Vertical rhythm:** 24 px between sections (e.g. above "NAJBLIŻSZE"), 12 px inside a block, 4 px between a title and its meta line.
- **Dashboard menu rows:** padding 12 px top and bottom, title + meta on the left, arrow 24 px on the right, 1 px `--line` between rows. No numbers.
- **"Najbliższe" (upcoming) list:** 2 columns: date column 64 px (`xs`, your dates in `--brand`, the other parent's in `--muted`), content column with item (`m`) and time · place (`s`, `--muted`) below it. Rows padded 8 px, separated by a 1 px `--row-hair` line.
- **Bottom navigation:** fixed, 1 px `--line` top line, 5 equal items, 56 px tall, plus the bottom safe-area inset. Leave 96 px of bottom padding on scrolling content.
- **Dashboard header:** padding 24 px × 20 px, eyebrow → 12 px → hero sentence → 12 px → handover info (two lines: "Przekazanie · {date}" with the date in 700, then "{place} · {who}"), logo tile bottom-right (section 2). The handover info keeps 80 px of right padding so it never runs under the tile.

---

## 7. Shape, lines, elevation

- **Radius:** 0 by default. Exceptions:
  - dots and status circles (50%),
  - the logo tile (10 px),
  - the active-tab pill behind the icon (16 px),
  - child-panel stones.
- **Lines:** 1 px `--line` between rows and under the bottom bar's top edge; 1 px `--row-hair` between sub-rows; 2 px `--brand` under the light dashboard header.
- **Shadows:** none in the parent app. Allowed only for phone mock-ups on boards and for the child-panel stones.
- **Textures:** none in the parent app. Child panel only: the olive grass background.

---

## 8. Components

### 8.1 Buttons

| Type | Style |
|---|---|
| Primary (action) | bg `--brand`, text `--on-brand`, Hanken 600 15 px, min-height 48 px, padding 0 20 px, radius 0 |
| Secondary | transparent, 1 px `--brand` border, text `--brand`, same size |
| Text link | Hanken 600 15 px in `--brand` with "→", tap area at least 44 px tall (use padding and a negative margin so the layout does not move) |
| Icon button | 44 × 44 px, line icon 24 px |

Each screen has one primary action. Destructive actions (Odrzuć) are secondary buttons with `--error` text and border, never filled.

### 8.2 Navigation (bottom bar)

- Order: **Start · Czat · Kalendarz · Finanse · Dziecko**. Each item has a line icon (24 px) above a word (`xs`).
- Inactive: icon stroke 1.6 px and label 500 in `--muted`.
- Active: **filled** icon in `--brand` on a `--card` pill (padding 4 px × 16 px, radius 16 px), label 700 in `--brand`, `aria-current="page"`.
- Every item is at least 56 px tall and one fifth of the bar wide.
- Sub-screens have a back link "← Wróć" at the top-left (Hanken 600, 44 px tall).
- Segmented toggles (Miesiąc / Tydzień): active option filled with `--brand`, text `--on-brand`.

### 8.3 Dashboard (reference: version 7)

1. Header (section 3.3 and 6): "DZIŚ" eyebrow, hero sentence about where the child is, two lines of handover info, logo tile.
2. Menu: four rows **Czat z {other parent} · Kalendarz · Finanse · Czat z {child}**. Each row: name (`l`), one meta line (`s`), arrow →. Meta in `--warn` 600 when something waits for the user ("1 nowa wiadomość", "1 do akceptacji · 120 zł"), else `--muted` 400.
3. "NAJBLIŻSZE" eyebrow with "Wszystkie →" on the right, then three upcoming events (section 6).
4. Bottom navigation (8.2).

### 8.4 Tags / status

Square, UPPERCASE `xs` 600, padding 3 px 7 px.

| Status | Background | Text | Border |
|---|---|---|---|
| Do akceptacji (pending) | `--bg` | `#993002` | 1 px `#993002` |
| Zaakceptowany (accepted) | `#D7F7F3` | `#115A51` | none |
| Odrzucony (rejected) | `--bg` | `#A12106` | 1 px `#A12106` |
| Oddane (settled) | transparent | `--muted` | 1 px `--line` |

Parent chips: Parent A (Ty) = `--brand` with `--on-brand` text; Parent B = `--card` with `--ink` text.

### 8.5 Inputs

- 1 px `--brand` border, bg `--bg`, padding 12 px, 17 px text, radius 0. Focus: 2 px `--brand`.
- Labels are Hanken 600 13 px, placed above the field.
- Error text: `--error`, 15 px, below the field.

### 8.6 Calendar

- Day cells of Parent A (you) are filled `--parent-a-day` `#7AE6D8`; days of Parent B are filled `#D7F7F3`. Text on both: `--ink`.
- Legend: Parent A `#115A51`, Parent B `#D7F7F3` with a 1 px `#7AE6D8` border.
- Today: 2 px `--brand` square around the date number.
- Week view, care plan and supported rhythms: unchanged from version 1 (whole row clickable; changes apply after "+ Zatwierdź"; rhythms: co drugi tydzień, 2-2-3, 5/2, weekend co drugi).
- These calendar colours are derived from the dashboard rules and have not been tested on a calendar screen yet. Verify contrast and legibility on the first calendar build.

### 8.7 Finance (direction "E — editorial", recoloured)

- Business rules are unchanged: no child support (alimenty); payments are only recorded, never transferred; OCR reads the amount only and the parent confirms it; split options 50/50, 60/40, 70/30, 40/60, 30/70, 100% payer, 100% other parent; default categories can be extended with "+ Dodaj własną kategorię".
- Balance: eyebrow, a sentence in `s` ("Marek ma Ci oddać"), the amount in `hero` (Newsreader 34 px) with "zł" in the same style. No frame.
- Operations: grouped by date; right column shows the effect on the user's balance: "+" in `--brand`, "−" in `--ink`; pending amounts `--muted` with "po akceptacji"; rejected struck through with "nie liczy się"; settled `--muted` with "rozliczone".
- "Do decyzji": pending items from the other parent show Accept (primary) and Reject (secondary) inline; your own pending items show "czeka na akceptację Marka".
- Category and child colours: `TODO (not decided)` (section 3.4).

### 8.8 Account creation flow

Unchanged from version 1: Powitanie → O Tobie → Zgody → Zaproś → Dodaj dziecko → Start; "Krok X z 4" with 4 progress bars (filled `--brand`, empty `--line`); no "Wstecz" on steps 3 and 4; the tab is named "Zaproszenie"; no demo-mode link.

### 8.9 Icons

- Line icons: stroke 1.6 px (active: 2 px and filled), round caps and joins, 24 px, in `currentColor`.
- Bottom-bar icons: Start = house, Czat = speech bubble, Kalendarz = calendar, Finanse = wallet/card, Dziecko = person.
- No icons inside coloured circles. In content, prefer words and the arrow →.
- Full icon set: `TODO (not decided)`

---

## 9. Child panel (for children and teenagers)

A separate visual mode. No faces, no mascots, no illustrations.

- **Background:** unchanged. Dense grass texture in olive tones (asset `grass-olive.png`) with the top overlay `linear-gradient(rgba(24,26,12,.55), rgba(24,26,12,0))` 300 px high.
- **Text on grass:** `#F5EEE4`. Greeting "Cześć, Franek!" Hanken 700, 40 px, letter-spacing −1.2 px, text-shadow `0 2px 10px rgba(20,22,10,.5)`. Sub-line "Dziś śpisz u taty." Hanken 600, 15 px.

**Four stones** (irregular pebble-like ellipses, about 300 px wide, slightly rotated, bleeding off the screen edges).

**Stone colours from the Teal palette (approved by Kinga, 30 Nov 2026).** Gradient top = fill lightened in HSL (t = 0.10–0.50); shadow tint = fill darkened 50% in HSL.

| Stone | Fill | Gradient top | Shadow tint | Text | Text contrast |
|---|---|---|---|---|---|
| Plan na dziś | `#115A51` | `#177A6E` | `#082D28` | `#F5EEE4` | 7.7:1 |
| Kalendarz | `#D7F7F3` | `#E2F9F6` | `#26C1AD` | `#1D1B17` | 15.1:1 |
| Czat | `#F97154` | `#FA846B` | `#A12106` | `#1D1B17` | 6.2:1 |
| Lista | `#7AE6D8` | `#8BE9DD` | `#1C9485` | `#1D1B17` | 11.6:1 |

**Stone "button" effect.** This is the only place gradients are allowed. Five layers:
1. a vertical gradient from the "gradient top" colour to the fill,
2. an inset top highlight in white at 45%, about 2.5 px,
3. an inset bottom shade in black at 22%, about 5 px,
4. a contact shadow `0 1.5px 1.2px rgba(0,0,0,.4)`,
5. a soft tinted drop shadow: blur 11 px, y +12 px, in the shadow-tint colour at 65%.

**Stone labels:** name Hanken 700, 34 px, letter-spacing −0.6 px; hint ("3 sprawy", "basen w środę", "2 nowe") Hanken 600, 17 px; each label rotated slightly (−6° to +5°). (The child panel keeps its own large sizes; the five-size scale in section 5 applies to the parent app.)

Inner screens and the contents of "Lista": `TODO (not decided)`.

---

## 10. Copy & voice

- Polish. Simple, warm, neutral toward both parents, never blaming.
- Use "Mama / Tata" or first names. "Ty" means the logged-in parent.
- Dates: "pon. 30.11, 17:00" in the header, "30 LIS" in lists. Amounts: "1 186,49 zł" (space thousands separator, comma decimal).
- Every statistic needs a source line.
- No emoji, and no exclamation marks in UI copy, except in marketing.

---

## 11. Do / Don't

| Do | Don't |
|---|---|
| Lines, whitespace, one serif hero line per screen | Filled card grids, several serif headings |
| Brand teal = brand, actions, Parent A | A third parent colour, or blue |
| Orange `#993002` = waiting for you | Orange or coral for decoration or headings |
| Logo in original colours, on a tile on coloured headers | Recoloured or monochrome logo on the dashboard |
| Icons + words in the bottom bar, filled active icon | Icon-only navigation, thin underline as the only active marker |
| Five type sizes, bold only where it matters | 11 px text, bold everywhere |
| Plain dates in a column | Coloured badges behind dates, numbered menu rows |

---

## 12. Open decisions (`TODO (not decided)`)

1. Logo clear space and monochrome version.
2. App-wide dark mode.
3. ~~Category colours and child colours in finance~~ — **done TD6 / T5** (DATA palette).
4. Full icon set.
5. Motion and animation guidelines.
6. Child-panel inner screens and "Lista" content (beyond §9 stones / T6 headers).
7. ~~Calendar colours (section 8.6)~~ — **done T5** (goldens + contrast on live calendar).
8. ~~Existing screens still on palette F~~ — **core parent + child hub done T1–T7**. Leftovers (Czat, Dokumenty, cookie banner, Ustawienia purple row, HTML mockups archive) listed in `impact-teal-7.md` → later stages / 6b / C13.

---

## 13. Review checklist (run after every screen)

- [ ] Only tokens from section 3 are used.
- [ ] Brand teal is used for actions and Parent A; light teal for Parent B; orange only for "waiting for you".
- [ ] Coral and purple appear only in the logo (and coral in the "Czat" stone).
- [ ] Every text pair is in section 4, or measures ≥ 4.5:1 (large text ≥ 3:1).
- [ ] Only the five sizes 13/15/17/22/34 px are used in the parent app; Newsreader appears on one line only.
- [ ] Spacing uses only 4/8/12/16/24/32/48 px; side gutter is 20 px.
- [ ] Radius is 0 except the allowed exceptions (section 7).
- [ ] No gradients, emoji, blue, illustrations, numbered menu rows or date badges.
- [ ] Touch targets are ≥ 44 px (bottom bar 56 px), and content is not hidden under the bottom bar.
- [ ] Works at 360–430 px width with no horizontal scroll, and Polish diacritics render correctly.

---

## 14. Decisions log

Overrides the guidelines where they differ. Precedence: (1) this table → (2) brand guidelines v2.0 → (3) dashboard v7 / mock-ups → (4) palette F (v1.0).

### Teal decisions (Kinga, 30 Nov 2026)

| # | Topic | Decision | Status |
|---|---|---|---|
| TD1 | Stage 6b (Ustawienia) | Paused at its Turn A in another chat. Do **not** touch settings layout in the Teal chat beyond token recolouring. Plan v9 stages 8 and 9 wait until T7 is merged. | Kinga, 30 Nov 2026 |
| TD2 | Calendar event-type / swap-status colours | Hard-coded blues/purples/etc. in `lib/models/calendar.dart` are **removed from the palette** in T5 → tokens. Do **not** change `EventType` / `SwapStatus` enums, names, stored values or icons. | Kinga, 30 Nov 2026 |
| TD3 | DATA colours | Finance category and child colours use the DATA palette below. Names **always** shown as text next to the colour. Colours only as dots 8 px, thin bars 3–8 px, or a 4 px left stripe — never as text or large fills. | Kinga, 30 Nov 2026 |
| TD4 | Logo | Original colours, never recoloured; no cream pill. On coloured dashboard header: logo tile per book §2. | Kinga, 30 Nov 2026 |
| TD5 | Dark theme / colour-scheme picker | Dark theme stays forced off (C8 still holds). Colour-scheme picker stays hidden; enum and stored server value unchanged (C7 still holds). | Kinga, 30 Nov 2026 |
| TD6 | DATA palette | Category/child DATA palette (table below) **zatwierdzone**. Use in T5. Supersedes book §3.4 / §12 item 3. | Kinga, 30 Nov 2026 |
| TD7 | `BrandTokens.line` naming | Color token is `lineColor` (`#7AE6D8`); existing `BorderSide line` stays and uses `lineColor`. | Kinga, 30 Nov 2026 (GO T1) |
| TD8 | `headerParentA` in T1 | Temporary light `#D7F7F3` (= card) until T3 brings dark `#115A51` header + light text. **Closed in T3** (`headerParentA` = `#115A51`). | Kinga, 30 Nov 2026 (GO T1); closed T3 |
| TD9 | Bottom tab „Dziecko” | Book §8.2 lists **Dziecko** as 5th tab. **Deferred to plan stage 11.** Until then parent bar stays **Start · Czat · Kalendarz · Finanse · Dokumenty** (+ Eksporty behind flag). T4 = visual restyle only (icons + labels + active pill). Children stay in Ustawienia. | Kinga, 30 Nov 2026 (GO T4) |

| TD10 | `--bg` muślin | App background / `--on-brand` / `--dark-text` = **`#F5EEE4`** (Kinga choice 29 Nov 2026). Supersedes interim Teal `#FBF9F7` for these tokens. Icon + splash use the same muslin. | Kinga, 1 Dec 2026 (GO stage 8) |

#### DATA palette (TD3 / TD6)

| Token | Hex | Used for |
|---|---|---|
| `dataSchool` | `#115A51` | Szkoła |
| `dataHealth` | `#D12B07` | Zdrowie |
| `dataActivity` | `#198779` | Zajęcia |
| `dataClothes` | `#6B2102` | Ubrania |
| `dataFood` | `#7AE6D8` + 1 px `#115A51` ring | Jedzenie |
| `dataHoliday` | `#393630` | Wakacje |
| `dataOther` | transparent + 1.5 px `#393630` ring | Inne |
| user categories | cycle school→health→activity→clothes→food→holiday | name always shown |
| `childFirst` | `#D12B07` | 1st child |
| `childSecond` | `#198779` | 2nd child |
| `childThird` / `childFourth` | `#6B2102` / `#393630` | 3rd+ |
| `childBoth` | `#1D1B17` | Oboje |

Do **not** use `#993002` (warn) or `#A12106` (error) as data colours.

### Still-valid C-decisions from v1 §14

| # | Topic | Decision | Status |
|---|---|---|---|
| C1 | Web version | Absolutely untouched. Netlify builds web from `main`. Nothing from rebrand merges into `main`. SYNC is one-way `main` → rebrand/integration. | Still valid |
| C2 | Testing | CI on every PR + screenshot script; Kinga simulator check; TestFlight at end. No Android yet. | Still valid |
| C3 | Status `disputed` | Label **"Sporny"** (not "Odrzucony"). Do not change balance logic. | Still valid |
| C4 | Registration & login | Visual only; steps/order/logic unchanged. | Still valid |
| C5 | Split & PDF receipts | Presentation only; if web-only path fails on iOS → STOP. | Still valid |
| C6 | Small brand elements | App icon, splash, notification icon in scope (Stage 8). | Closed in Stage 8 (iOS icon/splash; Android notification asset prepared, wiring later) |
| C7 | Colour-scheme picker | Enum + stored value unchanged; picker hidden. | Still valid (reinforced by TD5) |
| C8 | Dark theme | Force `ThemeMode.light`; hide toggle; do not change stored preference. | Still valid (reinforced by TD5) |
| C10 | Child panel "Lista" stone | Opens the existing child to-do list. | Still valid |
| C11 | Paywall instructions (22 Nov) | Not part of this plan. | Still valid |
| C12 | Code reviewer | No named developer; AI REVIEW GATE + soak as before. | Still valid |
| C13 | Czat & Dokumenty | Later phase; theme/token recolour only until then. | Still valid |
| C14 | Kill switches | Server flag for batch settle; default OFF. | Still valid |
| C15 | Rollout | App Store phased release (7 days). No Android. | Still valid |
| C16 | Custom categories | Dropped from plan v9 Stage 5c. DATA palette (TD6) colours existing categories only. | Still valid |
| C17 | Settle undo | Either parent within 1 hour (server time). | Still valid |
| C18 | End of mobile fork | Web adopts rebrand later under its own plan (option A). | Still valid |

### Superseded by v2.0 / Teal stages

| # | Topic | Note |
|---|---|---|
| C9 | Bottom tabs | **SUPERSEDED by Teal §8.2 + T4 + TD9:** visual = icons + words + filled active icon on card pill. Tab list keeps **Dokumenty** (not Dziecko) until stage 11 (TD9). |
| Palette F colours | olive / terracotta / acqua as brand | **SUPERSEDED by v2.0 Teal** TOKEN MAP (T1). |
| Book §3.4 / §12.3 data colours TODO | | **SUPERSEDED by TD6** (approved). |
