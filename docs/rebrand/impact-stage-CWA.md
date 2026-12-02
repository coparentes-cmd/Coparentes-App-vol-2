# Impact — Stage C-WA (chat WhatsApp) + uzupełnienie 11–12

## PODSUMOWANIE DLA KINGI

1. Lista jak mockup: eyebrow nazwy rodziny, „Czat” Newsreader, paski kolorów, linia + koral, meta „N rozmów · M nieprzeczytane”.
2. Rozmowa: tytuł Newsreader + linia/koral, bez litery-awatara, SafeArea (nie wchodzi pod zegar).
3. Ryzyko: **NISKIE** — tylko wygląd czatu.
4. Nieprzeczytane w liście: badge koralowy (`accent`) z tekstem `ink`.
5. Pytania: czy zakładki filtrów mają zostać w brzoskwiniowej karcie (mockup ich tam nie ma) — na razie zostają. Merge tylko po `MERGE OK`.

## Status Tur

- Punkty 1–10: wykonane wcześniej (merge PR #45 do `rebrand/integration`).
- Punkty **11–12**: Tura B — commit `feat(chat): serif titles + brand line (C-WA 11-12)` na `rebrand/chat-whatsapp`.

## ALLOWED LIST (11–12)

- `lib/features/messaging/messaging_screen.dart` — `_buildChatListScaffold` (11), `_buildConversationBackHeader` (12)
- `lib/features/messaging/thread_screen.dart` — nagłówek `build()` (12)
- `test/stage_cwa_czat_whatsapp_test.dart` — asercje k–m
- `test/goldens/stage_10_czat_test.dart` + golden PNGs (przegenerowanie)
- `docs/rebrand/impact-stage-CWA.md` (ten plik)

## 11) Lista — Newsreader + linia

- `headerHeight: titleRowHeight + 48`
- `headerColor: BrandTokens.highlight`
- `header: Stack` z `BrandText.hero` 44 / `lineColor` h3 / `accent` 22×11

## 12) Rozmowa — Newsreader + linia

- Tytuł: `BrandText.hero` fontSize 26
- Nagłówek owinięty w `Stack(clipBehavior: Clip.none)` + linia h2 + accent 16×8 przy `bottom: -3`
- Dotyczy `_buildConversationBackHeader` i nagłówka w `thread_screen.dart`

## Web

Zmiany tylko na `rebrand/chat-whatsapp` → PR do `rebrand/integration`. Nic nie idzie na `main` / Netlify bez osobnej zgody.

## Testy

1. `flutter analyze`
2. `test/stage_10_czat_contract_test.dart`
3. `test/goldens/stage_10_czat_test.dart` (+ update-goldens)
4. `test/stage_cwa_czat_whatsapp_test.dart` (w tym k–m)
5. Ręcznie: iPhone SE + 16 Pro — „Czat” nie nachodzi na linię; długa nazwa z ellipsis

## MERGE

**Nie mergować bez `MERGE OK`.**
